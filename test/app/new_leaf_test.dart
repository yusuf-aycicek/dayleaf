import 'dart:io';

import 'package:dayleaf/app/daily_wallpaper_service.dart';
import 'package:dayleaf/core/clock.dart';
import 'package:dayleaf/data/app_store.dart';
import 'package:dayleaf/data/content_repository.dart';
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
  late DailyWallpaperService service;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = AppStore();
    port = FakePort();
    service = DailyWallpaperService(
      store: store,
      content: ContentRepository(
        bundle: rootBundle,
        languages: const ['en', 'tr'],
      ),
      port: port,
      clock: FixedClock(DateTime(2026, 12, 24, 9)),
      systemLanguage: 'en',
    );
  });

  test('sets the leaf first, then the same leaf in other styles', () async {
    // It works with the daily change off: the user asked for it.
    await store.saveSettings(
      const UserSettings(
        categoryIds: ['motivation'],
        onboardingComplete: true,
        dailyChangeEnabled: false,
        target: WallpaperTarget.home,
      ),
    );
    final looks = <(String, String?)>[];
    for (var tap = 0; tap < 3; tap++) {
      final r = await service.newLeaf();
      expect(r.outcome, ApplyOutcome.applied);
      looks.add((r.pick!.item.id, r.pick!.styleName));
    }
    expect(port.applied, hasLength(3));
    expect({for (final (item, _) in looks) item}, hasLength(1));
    expect(looks[1].$2, isNot(looks[0].$2));
    expect(looks[2].$2, isNot(looks[1].$2));
  });

  test('does nothing before the app is set up', () async {
    expect((await service.newLeaf()).outcome, ApplyOutcome.notConfigured);
    expect(port.applied, isEmpty);
  });

  test('the job starts an entry point that exists', () {
    final job = File(
      'packages/wallpaper_bridge/android/src/main/kotlin/com/yusufaycicek/'
      'wallpaper_bridge/NewLeafTile.kt',
    ).readAsStringSync();
    final m = RegExp(r'"package:dayleaf/([\w/.]+)",\s*"(\w+)"')
        .firstMatch(job)!;
    expect(
      File('lib/${m[1]}').readAsStringSync(),
      contains("@pragma('vm:entry-point')\nFuture<void> ${m[2]}()"),
    );
  });

  test('widget and tile texts exist in every language', () {
    const res = 'packages/wallpaper_bridge/android/src/main/res';
    Set<String> keys(String folder) => {
      for (final m in RegExp(
        'name="(\\w+)"',
      ).allMatches(File('$res/$folder/dl_strings.xml').readAsStringSync()))
        m[1]!,
    };
    final all = keys('values');
    for (final l in appLanguages.where((l) => l != 'en')) {
      // Android still calls Indonesian "in".
      expect(keys('values-${l == 'id' ? 'in' : l}'), all, reason: l);
    }
  });
}
