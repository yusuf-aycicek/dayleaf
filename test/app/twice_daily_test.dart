import 'package:dayleaf/app/daily_wallpaper_service.dart';
import 'package:dayleaf/core/clock.dart';
import 'package:dayleaf/data/app_store.dart';
import 'package:dayleaf/data/content_repository.dart';
import 'package:dayleaf/domain/progress.dart';
import 'package:dayleaf/domain/user_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../helpers/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppStore store;
  late FakePort port;
  late FixedClock clock;
  late DailyWallpaperService service;
  final content = ContentRepository(
    bundle: rootBundle,
    languages: const ['en', 'tr'],
  );

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = AppStore();
    port = FakePort();
    clock = FixedClock(DateTime(2026, 12, 24, 9));
    service = DailyWallpaperService(
      store: store,
      content: content,
      port: port,
      clock: clock,
      systemLanguage: 'en',
    );
  });

  Future<ApplyOutcome> run([
    ApplyTrigger trigger = ApplyTrigger.background,
  ]) async => (await service.ensureToday(trigger: trigger)).outcome;

  Future<void> save({required bool twice, List<String>? categories}) =>
      store.saveSettings(
        UserSettings(
          categoryIds: categories ?? const ['motivation'],
          onboardingComplete: true,
          target: WallpaperTarget.home,
          twiceDaily: twice,
        ),
      );

  test('a new leaf at 18:00, each applied once', () async {
    await save(twice: true);
    expect(await run(), ApplyOutcome.applied);
    clock.value = DateTime(2026, 12, 24, 17, 59);
    expect(await run(), ApplyOutcome.alreadyApplied);
    clock.value = DateTime(2026, 12, 24, 18);
    expect(await run(), ApplyOutcome.applied);
    clock.value = DateTime(2026, 12, 24, 23);
    expect(await run(), ApplyOutcome.alreadyApplied);
    expect(port.applied, hasLength(2));

    final [morning, evening] = (await store.loadProgress()).history;
    expect((morning.slot, evening.slot), (0, 1));
    expect(evening.itemId, isNot(morning.itemId));
    expect(evening.styleName, isNot(morning.styleName));

    clock.value = DateTime(2026, 12, 25, 0, 30);
    expect(await run(), ApplyOutcome.applied);
    final next = (await store.loadProgress()).history.last;
    expect((next.day - evening.day, next.slot), (1, 0));
    expect(next.styleName, isNot(evening.styleName));
  });

  test('switched off, the evening keeps the leaf of the day', () async {
    await save(twice: false);
    await run();
    clock.value = DateTime(2026, 12, 24, 20);
    expect(await run(), ApplyOutcome.alreadyApplied);
  });

  test('every interest gets its turn', () async {
    await save(
      twice: true,
      categories: ['git_commands', 'space', 'motivation'],
    );
    final seen = <String>[];
    for (final (day, hour) in [(24, 9), (24, 19), (25, 9), (25, 19)]) {
      clock.value = DateTime(2026, 12, day, hour);
      seen.add((await service.todaysPick())!.categoryId);
    }
    expect(seen.take(3).toSet(), hasLength(3));
    expect(seen[3], seen[0]);
  });

  test('another style changes the current leaf only', () async {
    await save(twice: true);
    await run();
    clock.value = DateTime(2026, 12, 24, 19);
    await run();
    final before = (await store.loadProgress()).history;
    final style = await service.tryAnotherStyle();
    final after = (await store.loadProgress()).history;
    expect(after.first.styleName, before.first.styleName);
    expect((after.last.styleName, after.last.trialStyle), (style, true));
  });

  test('slots are saved; entries without one are the morning', () {
    const e = HistoryEntry(day: 3, slot: 1, itemId: 'a', categoryId: 'space');
    expect(HistoryEntry.fromJson(e.toJson()).slot, 1);
    expect(HistoryEntry.fromJson(e.toJson()..remove('slot')).slot, 0);
  });
}
