import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show decodeImageFromList;

import '../core/app_config.dart';
import '../core/clock.dart';
import '../data/app_store.dart';
import '../data/content_models.dart';
import '../data/content_repository.dart';
import '../domain/content_selector.dart';
import '../domain/progress.dart';
import '../domain/spaced_repetition.dart';
import '../domain/user_settings.dart';
import '../l10n/gen/app_localizations.dart';
import '../platform/home_widget_port.dart';
import '../platform/photo_port.dart';
import '../platform/wallpaper_port.dart';
import '../domain/style_selector.dart';
import '../rendering/layout.dart';
import '../rendering/wallpaper_renderer.dart';
import 'style_repository.dart';
import 'wallpaper_text.dart';

enum ApplyTrigger { appOpen, background, user, settingsChanged }

enum ApplyOutcome {
  applied,

  /// Today's wallpaper with these settings is already set: nothing to do.
  alreadyApplied,
  notConfigured,
  dailyChangeOff,
  noContent,
  failed,
}

class ApplyResult {
  const ApplyResult(this.outcome, {this.pick, this.error});

  final ApplyOutcome outcome;
  final DailyPick? pick;
  final Object? error;

  @override
  String toString() =>
      'ApplyResult(${outcome.name}${pick == null ? '' : ', ${pick!.item.id}'}${error == null ? '' : ', $error'})';
}

/// Orchestrates one day: choose content, render it, set it as wallpaper.
/// Used by the UI and by the background job, so both behave the same.
class DailyWallpaperService {
  DailyWallpaperService({
    required this.store,
    required this.content,
    required this.port,
    this.clock = const SystemClock(),
    this.systemLanguage,
    this.homeWidget,
    this.photos,
    StyleRepository? styles,
  }) : styles = styles ?? StyleRepository(languages: appLanguages);

  final AppStore store;
  final ContentRepository content;
  final WallpaperPort port;
  final Clock clock;
  final StyleRepository styles;

  /// The home screen widget; null where there is none (tests).
  final HomeWidgetPort? homeWidget;

  /// The user's own background photo; null where there is none (tests).
  final PhotoPort? photos;
  (String, ui.Image)? _photo;

  /// Overrides the platform locale (tests).
  final String? systemLanguage;

  static const _fallbackSize = (1080, 2400);
  Future<void>? _running;

  /// Today, honoring the debug "pretend it is N days later" offset.
  Future<int> today() async {
    final offset = kDebugMode ? await store.loadDebugDayOffset() : 0;
    return dayIndexOf(clock.now()) + offset;
  }

  /// The bundled content plus the user's own list.
  Future<ContentLibrary> library() async => (await content.load()).withCategory(
    ContentCatalog.myList.id,
    [for (final i in await store.loadMyList()) i.toContent()],
  );

  String languageFor(UserSettings settings) {
    final code =
        settings.languageCode ??
        systemLanguage ??
        ui.PlatformDispatcher.instance.locale.languageCode;
    final supported = AppLocalizations.supportedLocales.map(
      (l) => l.languageCode,
    );
    return supported.contains(code) ? code : 'en';
  }

  /// Language of word meanings: the user's choice, else the interface
  /// language.
  String meaningLanguageFor(UserSettings settings) {
    final code = settings.meaningLanguageFor(languageFor(settings));
    return appLanguages.contains(code) ? code : languageFor(settings);
  }

  /// Makes sure today's wallpaper is set. Cheap when it already is: the
  /// check uses only stored settings and progress, without loading content
  /// or rendering, so the periodic job exits in milliseconds.
  Future<ApplyResult> ensureToday({
    required ApplyTrigger trigger,
    bool force = false,
  }) async {
    // Serialize calls in this engine (e.g. app open + settings change).
    while (_running != null) {
      await _running;
    }
    final done = Completer<void>();
    _running = done.future;
    try {
      final marked = await collectWidgetMarks();
      final result = await _ensureToday(trigger, force);
      // The cheap early exit loads no content, so it leaves the widget
      // alone unless a mark changed.
      if (marked || result.pick != null) await refreshWidget();
      if (trigger == ApplyTrigger.background) {
        await store.appendBackgroundLog(
          '${DateTime.now().toIso8601String().substring(0, 19)} ${result.outcome.name}'
          '${result.pick == null ? '' : ' ${result.pick!.item.id}'}',
        );
      }
      return result;
    } finally {
      _running = null;
      done.complete();
    }
  }

  Future<ApplyResult> _ensureToday(ApplyTrigger trigger, bool force) async {
    final settings = await store.loadSettings();
    if (!settings.onboardingComplete) {
      return const ApplyResult(ApplyOutcome.notConfigured);
    }
    if (trigger == ApplyTrigger.background && !settings.dailyChangeEnabled) {
      return const ApplyResult(ApplyOutcome.dailyChangeOff);
    }
    final day = await today();
    var progress = await store.loadProgress();
    final language = languageFor(settings);

    // Fast path: nothing changed since the last apply today.
    final slot = settings.slotAt(clock.now());
    final entry = progress.entryFor(day, slot);
    if (!force &&
        entry != null &&
        settings.categoryIds.contains(entry.categoryId) &&
        progress.lastApplied?.day == day) {
      final style = await _styleFor(
        day,
        slot,
        entry.categoryId,
        settings,
        progress,
      );
      if (progress.lastApplied?.key ==
          applyKey(entry.itemId, style, settings, language)) {
        return const ApplyResult(ApplyOutcome.alreadyApplied);
      }
    }

    try {
      final library = await this.library();
      final (unstyled, picked) = ContentSelector(library)
          .pickForDay(day, settings, progress, slot: slot);
      progress = picked;
      if (unstyled == null) {
        await store.saveProgress(progress);
        return const ApplyResult(ApplyOutcome.noContent);
      }
      final DailyPick pick;
      (pick, progress) = await _styled(unstyled, settings, progress);
      final key = applyKey(pick.item.id, pick.styleName, settings, language);
      if (!force &&
          progress.lastApplied?.day == day &&
          progress.lastApplied?.key == key) {
        await store.saveProgress(progress);
        return ApplyResult(ApplyOutcome.alreadyApplied, pick: pick);
      }

      final (width, height) = await _displaySize();
      // The lock and home screens have their system UI in different
      // places, so each gets its own picture. Home goes first: setting it
      // alone would also change a lock screen that follows it.
      for (final screen in screensFor(settings.target)) {
        final rendered = await render(
          pick,
          settings,
          width: width,
          height: height,
          screen: screen,
        );
        try {
          final rgba = await WallpaperRenderer.encodeRgba(rendered.image);
          await port.apply(rgba, width, height, switch (screen) {
            .home => WallpaperTarget.home,
            .lock => WallpaperTarget.lock,
          });
        } finally {
          rendered.dispose();
        }
      }
      await store.saveProgress(
        progress.copyWith(
          lastApplied: AppliedWallpaper(day: day, key: key),
        ),
      );
      return ApplyResult(ApplyOutcome.applied, pick: pick);
    } catch (e, st) {
      debugPrint('dayleaf: applying the wallpaper failed: $e\n$st');
      // Keep the pick so the same content is retried, not a new one.
      await store.saveProgress(progress);
      return ApplyResult(ApplyOutcome.failed, error: e);
    }
  }

  /// Today's content without applying it (home screen preview).
  Future<DailyPick?> todaysPick() async {
    await collectWidgetMarks();
    final settings = await store.loadSettings();
    final library = await this.library();
    final (unstyled, picked) = ContentSelector(library).pickForDay(
      await today(),
      settings,
      await store.loadProgress(),
      slot: settings.slotAt(clock.now()),
    );
    if (unstyled == null) {
      await store.saveProgress(picked);
      return null;
    }
    final (pick, progress) = await _styled(unstyled, settings, picked);
    await store.saveProgress(progress);
    await refreshWidget();
    return pick;
  }

  /// Moves "I know this" taps made on the widget into the progress. True
  /// when there were any. A widget problem must never stop the wallpaper.
  Future<bool> collectWidgetMarks() async {
    final port = homeWidget;
    if (port == null) return false;
    try {
      final ids = await port.pendingKnown();
      if (ids.isEmpty) return false;
      var progress = await store.loadProgress();
      final day = await today();
      for (final id in ids) {
        progress = SpacedRepetition.markKnown(progress, id, day);
      }
      // Cleared only once saved, so a crash in between loses nothing.
      await store.saveProgress(progress);
      await port.clearKnown(ids);
      return true;
    } catch (e) {
      debugPrint('dayleaf: reading widget marks failed: $e');
      return false;
    }
  }

  /// Shows the stored pick of today on the home screen widget.
  Future<void> refreshWidget() async {
    final port = homeWidget;
    if (port == null) return;
    try {
      final settings = await store.loadSettings();
      final progress = await store.loadProgress();
      final entry = progress.entryFor(
        await today(),
        settings.slotAt(clock.now()),
      );
      final item = entry == null
          ? null
          : (await library()).findById(entry.itemId);
      if (item == null) return;
      final l10n = lookupAppLocalizations(ui.Locale(languageFor(settings)));
      final c = wallpaperContentFor(
        item,
        l10n: l10n,
        day: entry!.day,
        meaningLanguage: meaningLanguageFor(settings),
      );
      await port.update(
        WidgetSnapshot(
          itemId: item.id,
          badge: c.badge,
          title: c.title,
          subtitle: c.subtitle ?? c.body,
          canMark: item.canMark,
          known: progress.known.contains(item.id),
          knowLabel: l10n.iKnowThis,
        ),
      );
    } catch (e) {
      debugPrint('dayleaf: updating the widget failed: $e');
    }
  }

  /// The style of a leaf: the one stored for it when still allowed,
  /// otherwise a new pick that differs from the leaf before it.
  Future<String?> _styleFor(
    int day,
    int slot,
    String categoryId,
    UserSettings settings,
    ProgressState progress,
  ) async => StyleSelector.pick(
    day: day,
    categoryId: categoryId,
    settings: settings,
    choices: (await styles.load()).choices,
    today: progress.entryFor(day, slot)?.styleName,
    yesterday: progress.entryBefore(day, slot)?.styleName,
    todayIsTrial: progress.entryFor(day, slot)?.trialStyle ?? false,
  );

  /// "Try another style": today's content in a different style, for today
  /// only. The style settings do not change, so tomorrow follows them
  /// again. Nothing is applied; returns the new style's name.
  Future<String?> tryAnotherStyle() async {
    final day = await today();
    final settings = await store.loadSettings();
    final progress = await store.loadProgress();
    final slot = settings.slotAt(clock.now());
    final entry = progress.entryFor(day, slot);
    if (entry == null) return null;
    final next = StyleSelector.another(
      categoryId: entry.categoryId,
      choices: (await styles.load()).choices,
      current: await _styleFor(day, slot, entry.categoryId, settings, progress),
    );
    await store.saveProgress(progress.withTrialStyle(day, next, slot: slot));
    return next;
  }

  /// The Quick Settings tile: sets the current leaf if it is not on the
  /// screen yet, otherwise sets the same leaf in another style.
  Future<ApplyResult> newLeaf() async {
    final result = await ensureToday(trigger: ApplyTrigger.user);
    if (result.outcome != ApplyOutcome.alreadyApplied) return result;
    await tryAnotherStyle();
    return ensureToday(trigger: ApplyTrigger.user, force: true);
  }

  Future<(DailyPick, ProgressState)> _styled(
    DailyPick pick,
    UserSettings settings,
    ProgressState progress,
  ) async {
    final name = await _styleFor(
      pick.day,
      pick.slot,
      pick.categoryId,
      settings,
      progress,
    );
    return (
      pick.withStyle(name),
      progress.withStyle(pick.day, name, slot: pick.slot),
    );
  }

  Future<RenderedWallpaper> render(
    DailyPick pick,
    UserSettings settings, {
    required int width,
    required int height,
    WallpaperScreen screen = .home,
  }) async {
    final language = languageFor(settings);
    final l10n = lookupAppLocalizations(ui.Locale(language));
    final book = await styles.load();
    final recipe =
        book.byName(pick.styleName) ??
        book.byName(
          await _styleFor(
            pick.day,
            pick.slot,
            pick.categoryId,
            settings,
            const ProgressState(),
          ),
        )!;
    final content = wallpaperContentFor(
      pick.item,
      l10n: l10n,
      day: pick.day,
      meaningLanguage: meaningLanguageFor(settings),
    );
    return WallpaperRenderer.render(
      content: screen == .lock ? content.forLock() : content,
      recipe: recipe,
      width: width,
      height: height,
      screen: screen,
      photo: await _photoFor(settings.photoId),
    );
  }

  /// The decoded photo, kept because the history draws many small pictures.
  /// Null, so the style's own background is drawn, when the file is gone.
  Future<ui.Image?> _photoFor(String? id) async {
    if (id == null) return null;
    if (_photo case (final cached, final image) when cached == id) return image;
    try {
      final bytes = await photos?.read(id);
      if (bytes == null) return null;
      final image = await decodeImageFromList(bytes);
      _photo = (id, image);
      return image;
    } catch (e) {
      debugPrint('dayleaf: the photo could not be read: $e');
      return null;
    }
  }

  /// PNG of [pick] with the watermark, for sharing.
  Future<Uint8List> sharePng(DailyPick pick, UserSettings settings) async {
    final (w, h) = await _displaySize();
    final rendered = await render(pick, settings, width: w, height: h);
    try {
      final marked = await WallpaperRenderer.withWatermark(
        rendered.image,
        AppConfig.appName,
      );
      try {
        return await WallpaperRenderer.encodePng(marked);
      } finally {
        marked.dispose();
      }
    } finally {
      rendered.dispose();
    }
  }

  Future<(int, int)> _displaySize() async {
    try {
      final size = await port.displaySize();
      if (size != null) {
        await store.saveDisplaySize(size.$1, size.$2);
        return size;
      }
    } catch (e) {
      debugPrint('dayleaf: display size unavailable: $e');
    }
    return await store.loadDisplaySize() ?? _fallbackSize;
  }

  /// Everything that changes the picture. Bump the trailing version when
  /// the rendering changes so existing users get the new look.
  static String applyKey(
    String itemId,
    String? styleName,
    UserSettings s,
    String language,
  ) =>
      '$itemId|$styleName|${s.target.name}|$language|'
      '${s.meaningLanguageFor(language)}|r3'
      '${s.photoId == null ? '' : '|${s.photoId}'}';

  /// The screens to draw for [target], home first.
  static List<WallpaperScreen> screensFor(WallpaperTarget target) =>
      switch (target) {
        .home => const [.home],
        .lock => const [.lock],
        .both => const [.home, .lock],
      };
}

String categoryLabel(AppLocalizations l10n, String categoryId) =>
    switch (categoryId) {
      'english_words' => l10n.categoryEnglishWords,
      'english_idioms' => l10n.categoryEnglishIdioms,
      'german_words' => l10n.categoryGermanWords,
      'spanish_words' => l10n.categorySpanishWords,
      'french_words' => l10n.categoryFrenchWords,
      'software_tips' => l10n.categorySoftwareTips,
      'git_commands' => l10n.categoryGitCommands,
      'linux_commands' => l10n.categoryLinuxCommands,
      'sql_tips' => l10n.categorySqlTips,
      'keyboard_shortcuts' => l10n.categoryKeyboardShortcuts,
      'general_knowledge' => l10n.categoryGeneralKnowledge,
      'science' => l10n.categoryScience,
      'space' => l10n.categorySpace,
      'geography' => l10n.categoryGeography,
      'math_formulas' => l10n.categoryMathFormulas,
      'motivation' => l10n.categoryMotivation,
      'proverbs' => l10n.categoryProverbs,
      'philosophy_concepts' => l10n.categoryPhilosophyConcepts,
      'psychology_concepts' => l10n.categoryPsychologyConcepts,
      'etymology' => l10n.categoryEtymology,
      'my_list' => l10n.categoryMyList,
      _ => categoryId,
    };

/// Interface languages, which are also the content languages.
List<String> get appLanguages =>
    AppLocalizations.supportedLocales.map((l) => l.languageCode).toList();

/// Builds the service with the real platform pieces.
DailyWallpaperService createDailyWallpaperService({
  Clock clock = const SystemClock(),
}) => DailyWallpaperService(
  store: AppStore(),
  content: ContentRepository(languages: appLanguages, throwOnErrors: false),
  port: const AndroidWallpaperPort(),
  homeWidget: const AndroidHomeWidgetPort(),
  photos: const AndroidPhotoPort(),
  clock: clock,
);
