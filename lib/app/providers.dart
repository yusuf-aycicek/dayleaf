import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/content_models.dart';
import '../domain/content_selector.dart';
import '../domain/my_list.dart';
import '../domain/progress.dart';
import '../domain/progress_stats.dart';
import '../domain/spaced_repetition.dart';
import '../domain/user_settings.dart';
import '../platform/background_tasks.dart';
import '../rendering/style/style_book.dart';
import '../rendering/wallpaper_renderer.dart';
import 'daily_wallpaper_service.dart';

/// Overridden in tests with fakes.
final serviceProvider = Provider<DailyWallpaperService>(
  (ref) => createDailyWallpaperService(),
);

/// Turns the background job on or off as the settings say. Overridden in
/// widget tests.
final scheduleDailyProvider =
    Provider<Future<void> Function(UserSettings settings)>(
      (ref) =>
          (s) => s.dailyChangeEnabled
          ? BackgroundTasks.schedule(twiceDaily: s.twiceDaily)
          : BackgroundTasks.cancel(),
    );

final contentLibraryProvider = FutureProvider<ContentLibrary>(
  (ref) => ref.watch(serviceProvider).library(),
);

final styleBookProvider = FutureProvider<StyleBook>(
  (ref) => ref.watch(serviceProvider).styles.load(),
);

class SettingsNotifier extends AsyncNotifier<UserSettings> {
  @override
  Future<UserSettings> build() =>
      ref.watch(serviceProvider).store.loadSettings();

  /// Saves [change] and, once onboarding is done, keeps the job schedule
  /// and today's wallpaper in sync with it.
  Future<void> change(UserSettings Function(UserSettings) change) async {
    final current = state.value ?? await future;
    final next = change(current);
    state = AsyncData(next);
    final service = ref.read(serviceProvider);
    await service.store.saveSettings(next);
    if (!next.onboardingComplete) return;
    if (next.dailyChangeEnabled != current.dailyChangeEnabled ||
        next.twiceDaily != current.twiceDaily ||
        !current.onboardingComplete) {
      await ref.read(scheduleDailyProvider)(next);
    }
    // todayProvider watches this provider, so it re-runs by itself;
    // invalidating it from here is a circular dependency in Riverpod.
    if (current.onboardingComplete) {
      unawaited(
        service
            .ensureToday(trigger: ApplyTrigger.settingsChanged)
            .then((_) => ref.invalidate(progressProvider)),
      );
    }
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, UserSettings>(
  SettingsNotifier.new,
);

class ProgressNotifier extends AsyncNotifier<ProgressState> {
  @override
  Future<ProgressState> build() =>
      ref.watch(serviceProvider).store.loadProgress();

  Future<void> _save(ProgressState Function(ProgressState) change) async {
    // Re-read: the background job may have written in the meantime.
    final store = ref.read(serviceProvider).store;
    final next = change(await store.loadProgress());
    await store.saveProgress(next);
    state = AsyncData(next);
    // "I know this" also shows on the home screen widget.
    unawaited(ref.read(serviceProvider).refreshWidget());
  }

  Future<void> toggleFavorite(String itemId) =>
      _save((p) => p.toggleFavorite(itemId));

  Future<void> markKnown(String itemId) async {
    final today = await ref.read(serviceProvider).today();
    await _save((p) => SpacedRepetition.markKnown(p, itemId, today));
  }

  Future<void> markRepeat(String itemId) async {
    final today = await ref.read(serviceProvider).today();
    await _save((p) => SpacedRepetition.markRepeat(p, itemId, today));
  }

  Future<void> clearMark(String itemId) =>
      _save((p) => SpacedRepetition.clear(p, itemId));
}

final progressProvider = AsyncNotifierProvider<ProgressNotifier, ProgressState>(
  ProgressNotifier.new,
);

/// Streak, totals and the 12-week heat map.
final progressStatsProvider = FutureProvider<ProgressStats>((ref) async {
  final progress = await ref.watch(progressProvider.future);
  return ProgressStats.of(progress, await ref.watch(serviceProvider).today());
});

/// The user's own words, quotes and notes.
class MyListNotifier extends AsyncNotifier<List<MyListItem>> {
  @override
  Future<List<MyListItem>> build() =>
      ref.watch(serviceProvider).store.loadMyList();

  static String _newId([int n = 0]) =>
      'my_${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}_$n';

  /// Saves the list. When today's entry changed or went away, today's
  /// wallpaper is drawn again.
  Future<void> _save(List<MyListItem> next, {String? changed}) async {
    final service = ref.read(serviceProvider);
    await service.store.saveMyList(next);
    state = AsyncData(next);
    ref.invalidate(contentLibraryProvider);
    if (changed == null) return;
    final settings = await service.store.loadSettings();
    final entry = (await service.store.loadProgress()).entryFor(
      await service.today(),
      settings.slotAt(service.clock.now()),
    );
    if (entry?.itemId != changed) return;
    await service.ensureToday(
      trigger: ApplyTrigger.settingsChanged,
      force: true,
    );
    ref
      ..invalidate(progressProvider)
      ..invalidate(todayProvider);
  }

  Future<void> add(String text, String detail) async => _save([
    ...await future,
    MyListItem(id: _newId(), text: text, detail: detail),
  ]);

  Future<void> edit(MyListItem item) async => _save([
    for (final i in await future) i.id == item.id ? item : i,
  ], changed: item.id);

  Future<void> remove(String id) async => _save([
    for (final i in await future)
      if (i.id != id) i,
  ], changed: id);

  /// Undoes [remove].
  Future<void> restore(MyListItem item, int index) async {
    final items = [...await future];
    items.insert(index.clamp(0, items.length), item);
    await _save(items);
  }

  Future<({int added, int skipped})> import(String source) async {
    final r = MyListCsv.merge(await future, source, newId: _newId);
    if (r.added > 0) await _save(r.items);
    return (added: r.added, skipped: r.skipped);
  }
}

final myListProvider = AsyncNotifierProvider<MyListNotifier, List<MyListItem>>(
  MyListNotifier.new,
);

/// The user's background photo, for its preview in the settings.
final photoProvider = FutureProvider.autoDispose<Uint8List?>((ref) async {
  final id = (await ref.watch(settingsProvider.future)).photoId;
  return id == null ? null : ref.read(serviceProvider).photos?.read(id);
});

/// Today's pick (selecting it records it in the history).
final todayProvider = FutureProvider<DailyPick?>((ref) async {
  final settings = await ref.watch(settingsProvider.future);
  if (!settings.onboardingComplete) return null;
  final pick = await ref.read(serviceProvider).todaysPick();
  ref.invalidate(progressProvider);
  return pick;
});

/// PNG preview of today's wallpaper, rendered at half the screen
/// resolution (the layout is proportional, so it looks the same). Bytes
/// rather than a ui.Image: the widget can keep showing the previous
/// preview while a new one renders without touching a disposed image.
final previewProvider = FutureProvider.autoDispose<Uint8List?>((ref) async {
  final pick = await ref.watch(todayProvider.future);
  final settings = await ref.watch(settingsProvider.future);
  if (pick == null) return null;
  final service = ref.read(serviceProvider);
  final (w, h) = await ref.watch(displaySizeProvider.future);
  final rendered = await service.render(
    pick,
    settings,
    width: w ~/ 2,
    height: h ~/ 2,
  );
  try {
    return await WallpaperRenderer.encodePng(rendered.image);
  } finally {
    rendered.dispose();
  }
});

/// A small PNG of a past day's wallpaper (history and favorites), drawn
/// again from its item, day and style: nothing is stored on disk.
final thumbnailProvider = FutureProvider.autoDispose
    .family<Uint8List?, ({String itemId, int day, String? styleName})>((
      ref,
      key,
    ) async {
      final library = await ref.watch(contentLibraryProvider.future);
      final settings = await ref.watch(settingsProvider.future);
      final item = library.findById(key.itemId);
      if (item == null) return null;
      final (w, h) = await ref.watch(displaySizeProvider.future);
      const width = 270;
      final rendered = await ref
          .read(serviceProvider)
          .render(
            DailyPick(day: key.day, item: item, styleName: key.styleName),
            settings,
            width: width,
            height: (width * h / w).round(),
          );
      try {
        return await WallpaperRenderer.encodePng(rendered.image);
      } finally {
        rendered.dispose();
      }
    });

final displaySizeProvider = FutureProvider<(int, int)>((ref) async {
  final service = ref.read(serviceProvider);
  try {
    final size = await service.port.displaySize();
    if (size != null) return size;
  } catch (e) {
    debugPrint('dayleaf: $e');
  }
  return await service.store.loadDisplaySize() ?? (1080, 2400);
});
