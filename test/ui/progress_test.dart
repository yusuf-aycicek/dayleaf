import 'package:dayleaf/app/app.dart';
import 'package:dayleaf/app/daily_wallpaper_service.dart';
import 'package:dayleaf/app/providers.dart';
import 'package:dayleaf/app/style_repository.dart';
import 'package:dayleaf/core/clock.dart';
import 'package:dayleaf/data/app_store.dart';
import 'package:dayleaf/data/content_repository.dart';
import 'package:dayleaf/domain/progress.dart';
import 'package:dayleaf/domain/spaced_repetition.dart';
import 'package:dayleaf/domain/user_settings.dart';
import 'package:dayleaf/ui/home/today_screen.dart';
import 'package:dayleaf/ui/progress/progress_screen.dart';
import 'package:dayleaf/ui/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../helpers/fakes.dart';

void main() {
  final now = DateTime(2026, 12, 24, 9);
  late AppStore store;
  // Loaded once outside the fake-async test zone.
  final styles = StyleRepository(languages: const ['en', 'tr']);
  final content = ContentRepository(
    bundle: rootBundle,
    languages: const ['en', 'tr'],
  );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await content.load();
    await styles.load();
  });

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = AppStore();
    var progress = const ProgressState();
    for (var ago = 5; ago > 0; ago--) {
      progress = progress.withEntry(
        HistoryEntry(
          day: dayIndexOf(now) - ago,
          itemId: 'x$ago',
          categoryId: 'motivation',
        ),
      );
    }
    await store.saveProgress(
      SpacedRepetition.markKnown(progress, 'x1', dayIndexOf(now) - 1),
    );
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    UserSettings settings = const UserSettings(
      categoryIds: ['motivation'],
      onboardingComplete: true,
    ),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(1080, 2070);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await store.saveSettings(settings);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceProvider.overrideWithValue(
            DailyWallpaperService(
              store: store,
              content: content,
              port: FakePort(),
              clock: FixedClock(now),
              systemLanguage: 'en',
              styles: styles,
            ),
          ),
          scheduleDailyProvider.overrideWithValue((_) async {}),
        ],
        child: DayleafApp(locale: const Locale('en'), home: home),
      ),
    );
    await settle(tester);
  }

  testWidgets('the Today card counts today and opens the details', (
    tester,
  ) async {
    await show(tester, const TodayScreen());
    await tester.scrollUntilVisible(find.byType(ProgressCard), 300);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await settle(tester);
    // Five stored days and today's new leaf.
    expect(find.text('6'), findsNWidgets(2));
    expect(find.text('word learned'), findsOneWidget);
    await tester.tap(find.byType(ProgressCard));
    await settle(tester);
    expect(find.byType(HeatMap), findsOneWidget);
    expect(find.text('6 days with a leaf'), findsOneWidget);
  });

  testWidgets('hidden when switched off in the settings', (tester) async {
    await show(tester, const SettingsScreen());
    await tester.ensureVisible(find.text('Show progress'));
    await settle(tester);
    await tester.tap(find.text('Show progress'));
    await settle(tester);
    final saved = await store.loadSettings();
    expect(saved.showProgress, isFalse);

    await show(tester, const TodayScreen(), settings: saved);
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await settle(tester);
    expect(find.byType(ProgressCard), findsNothing);
  });

  testWidgets('lays out at a large text size', (tester) async {
    await show(tester, const ProgressScreen(), textScale: 2);
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });
}
