import 'package:dayleaf/app/app.dart';
import 'package:dayleaf/app/daily_wallpaper_service.dart';
import 'package:dayleaf/app/providers.dart';
import 'package:dayleaf/app/style_repository.dart';
import 'package:dayleaf/core/app_config.dart';
import 'package:dayleaf/core/clock.dart';
import 'package:dayleaf/data/app_store.dart';
import 'package:dayleaf/data/content_repository.dart';
import 'package:dayleaf/domain/user_settings.dart';
import 'package:dayleaf/data/content_models.dart';
import 'package:dayleaf/ui/design/components.dart';
import 'package:dayleaf/ui/history/history_screen.dart';
import 'package:dayleaf/ui/home/home_shell.dart';
import 'package:dayleaf/ui/onboarding/onboarding_screen.dart';
import 'package:dayleaf/ui/settings/about_screen.dart';
import 'package:dayleaf/ui/settings/settings_screen.dart';
import 'package:dayleaf/ui/widgets/ya_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../helpers/fakes.dart';

void main() {
  late AppStore store;
  // Loaded once outside the fake-async test zone; a bundle load started
  // inside one test can never finish in the next.
  final styles = StyleRepository(languages: const ['en', 'tr']);
  final content = ContentRepository(
    bundle: rootBundle,
    languages: const ['en', 'tr'],
  );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await styles.load();
    await content.load();
  });

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = AppStore();
    PackageInfo.setMockInitialValues(
      appName: 'Dayleaf',
      packageName: 'com.example',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  /// A phone-sized screen (360x690 dp) with the given system text scale.
  void phone(WidgetTester tester, {double textScale = 1}) {
    tester.view.physicalSize = const Size(1080, 2070);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> show(WidgetTester tester, Widget home) async {
    final service = DailyWallpaperService(
      store: store,
      content: content,
      port: FakePort(),
      clock: FixedClock(DateTime(2026, 11, 6, 9)),
      systemLanguage: 'en',
      styles: styles,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceProvider.overrideWithValue(service),
          scheduleDailyProvider.overrideWithValue((_) async {}),
        ],
        child: DayleafApp(locale: const Locale('en'), home: home),
      ),
    );
    await settle(tester);
  }

  testWidgets('logo and name sit on the first onboarding page only', (
    tester,
  ) async {
    phone(tester);
    await show(tester, const OnboardingScreen());
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.byType(YaLogo), findsOneWidget);
    expect(find.text(AppConfig.developerName), findsOneWidget);
    expect(find.text('No ads'), findsOneWidget);

    await tester.ensureVisible(find.byType(PrimaryButton));
    await settle(tester);
    await tester.tap(find.byType(PrimaryButton));
    await settle(tester);
    expect(find.text('2 / 5'), findsOneWidget);
    expect(find.byType(YaLogo), findsNothing);
    expect(find.text(AppConfig.developerName), findsNothing);
  });

  testWidgets('settings ends with the About card; About has the details', (
    tester,
  ) async {
    phone(tester);
    await store.saveSettings(const UserSettings(onboardingComplete: true));
    await show(tester, const SettingsScreen());
    expect(find.text('CONTENT'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await settle(tester);
    expect(find.byType(YaLogo), findsOneWidget);
    expect(
      find.text('${AppConfig.appName} 1.0 · ${AppConfig.developerName}'),
      findsOneWidget,
    );

    await show(tester, const AboutScreen());
    expect(find.byType(YaLogo), findsOneWidget);
    expect(find.text(AppConfig.developerName), findsOneWidget);
    expect(find.textContaining('1.0.0'), findsOneWidget);
    expect(find.text('Source code on GitHub'), findsOneWidget);
  });

  testWidgets('settings: English level and the meaning language', (
    tester,
  ) async {
    phone(tester);
    await store.saveSettings(
      const UserSettings(
        languageCode: 'en',
        onboardingComplete: true,
        categoryIds: ['english_words'],
      ),
    );
    await show(tester, const SettingsScreen());
    // An English interface still offers the English level.
    expect(find.text('English level'), findsOneWidget);
    expect(find.text('Meaning language'), findsOneWidget);
    await tester.tap(find.text('Meaning language'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Türkçe'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Türkçe'));
    await settle(tester);
    expect((await store.loadSettings()).meaningLanguageCode, 'tr');
    expect(find.text('Türkçe'), findsOneWidget);
  });

  // Overflow ("RenderFlex overflowed") is reported as a test failure, so
  // these only need to visit the screens at a large system font size, at
  // 360 dp and in both themes.
  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      final name = 'at text scale $scale${dark ? ', dark' : ''}';

      void setUpPhone(WidgetTester tester) {
        phone(tester, textScale: scale);
        if (dark) {
          tester.platformDispatcher.platformBrightnessTestValue =
              Brightness.dark;
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
        }
      }

      testWidgets('onboarding steps lay out $name', (tester) async {
        setUpPhone(tester);
        await show(tester, const OnboardingScreen());
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2000),
        );
        await settle(tester);
        await tester.ensureVisible(find.byType(PrimaryButton));
        await settle(tester);
        await tester.tap(find.byType(PrimaryButton));
        await settle(tester);

        // Interests: an English speaker is offered "English word" too.
        // Picking it shows its level picker and the meaning language.
        expect(find.text('Meaning language · English'), findsNothing);
        await reveal(tester, find.text('English word'));
        await tester.tap(find.text('English word'));
        await settle(tester);
        expect(find.text('C1'), findsOneWidget);
        await reveal(tester, find.text('B2'));
        await tester.tap(find.text('B2'));
        await settle(tester);
        expect((await store.loadSettings()).levelFor('en'), CefrLevel.b2);
        // Meanings follow the interface until another language is picked.
        await reveal(tester, find.text('Meaning language · English'));
        await reveal(tester, find.text('TR'));
        await tester.tap(find.text('TR'));
        await settle(tester);
        expect(find.text('Meaning language · Türkçe'), findsOneWidget);
        expect((await store.loadSettings()).meaningLanguageCode, 'tr');
        expect(find.text('Continue · 1 selected'), findsOneWidget);

        Future<void> next() async {
          await tester.tap(find.byType(PrimaryButton));
          await settle(tester);
        }

        await next();
        expect(find.text('3 / 5'), findsOneWidget);
        expect(find.text('Which styles?'), findsOneWidget);
        await next();
        await reveal(tester, find.text('Lock screen'));
        await tester.tap(find.text('Lock screen'));
        await settle(tester);
        await next();
        expect(find.text('5 / 5'), findsOneWidget);
      });

      testWidgets('the style page lays out and saves choices $name', (
        tester,
      ) async {
        setUpPhone(tester);
        await store.saveSettings(
          const UserSettings(
            onboardingComplete: true,
            categoryIds: ['english_words'],
          ),
        );
        await show(tester, const SettingsScreen());
        await tester.scrollUntilVisible(find.text('Style'), 100);
        await settle(tester);
        expect(find.text('Surprise · all families'), findsOneWidget);
        await tester.tap(find.text('Style'));
        await settle(tester);
        expect(find.text('Surprise me every day'), findsOneWidget);
        final familyOn = find.byIcon(Icons.check_circle_rounded);
        expect(familyOn, findsWidgets);

        // In surprise mode the family heading toggles the family.
        await Scrollable.ensureVisible(
          tester.element(familyOn.first),
          alignment: 0.3,
        );
        await settle(tester);
        await tester.tap(familyOn.first);
        await settle(tester);
        expect(
          (await store.loadSettings()).styleFamilies,
          isNot(contains('dictionary')),
        );

        await Scrollable.ensureVisible(
          tester.element(find.byType(InkSwitch)),
          alignment: 0.3,
        );
        await settle(tester);
        await tester.tap(find.byType(InkSwitch));
        await settle(tester);
        expect((await store.loadSettings()).styleSurprise, isFalse);
        expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
        await tester.drag(find.byType(ListView).first, const Offset(0, -3000));
        await settle(tester);
      });

      testWidgets('settings and About lay out $name', (tester) async {
        setUpPhone(tester);
        await store.saveSettings(
          const UserSettings(
            onboardingComplete: true,
            categoryIds: ['english_words', 'german_words'],
          ),
        );
        await show(tester, const SettingsScreen());
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await settle(tester);
        await show(tester, const AboutScreen());
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await settle(tester);
      });

      testWidgets('the empty history shows a sample $name', (tester) async {
        setUpPhone(tester);
        await store.saveSettings(
          const UserSettings(
            onboardingComplete: true,
            categoryIds: ['motivation'],
          ),
        );
        await show(tester, const HistoryScreen());
        expect(find.text('No leaves yet'), findsOneWidget);
        expect(find.text('Sample'), findsOneWidget);
        expect(find.byType(Image), findsOneWidget);
      });

      testWidgets('today, history and favorites lay out $name', (tester) async {
        setUpPhone(tester);
        await store.saveSettings(
          const UserSettings(
            onboardingComplete: true,
            categoryIds: ['german_words'],
          ),
        );
        await show(tester, const HomeShell());
        expect(find.text('Today'), findsWidgets);
        expect(find.text('Surprise'), findsOneWidget);
        await reveal(tester, find.text('I know this'));
        await tester.tap(find.text('I know this'));
        await settle(tester);
        expect((await store.loadProgress()).known, isNotEmpty);
        await reveal(tester, find.text('Favorite'));
        await tester.tap(find.text('Favorite'));
        await settle(tester);
        final style = (await store.loadProgress()).history.last.styleName;
        await reveal(tester, find.text('Try another style'));
        await tester.tap(find.text('Try another style'));
        await settle(tester);
        expect(find.textContaining('Just for today'), findsOneWidget);
        final trial = (await store.loadProgress()).history.last;
        expect((trial.trialStyle, trial.styleName == style), (true, false));
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await settle(tester);

        await tester.tap(find.text('History'));
        await settle(tester);
        expect(find.textContaining('2026'), findsOneWidget);
        await tester.tap(find.text('Favorites'));
        await settle(tester);
        expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
        expect(find.textContaining('2026'), findsOneWidget);
      });
    }
  }
}

/// pumpAndSettle never settles while the logo cursor blinks, so pump a
/// fixed amount of time instead; async storage gets real time to finish.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Scrolls [finder] into the upper part of its list, clear of any fixed
/// bar at the bottom.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    // It may be above, scrolled out of the lazily built list.
    await tester.drag(find.byType(ListView).first, const Offset(0, 5000));
    await settle(tester);
  }
  await tester.scrollUntilVisible(
    finder,
    100,
    scrollable: find.byType(Scrollable).first,
  );
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.3);
  await settle(tester);
}
