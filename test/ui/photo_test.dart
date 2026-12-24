import 'dart:ui' as ui;

import 'package:dayleaf/app/app.dart';
import 'package:dayleaf/app/daily_wallpaper_service.dart';
import 'package:dayleaf/app/providers.dart';
import 'package:dayleaf/app/style_repository.dart';
import 'package:dayleaf/core/clock.dart';
import 'package:dayleaf/data/app_store.dart';
import 'package:dayleaf/data/content_repository.dart';
import 'package:dayleaf/domain/user_settings.dart';
import 'package:dayleaf/rendering/wallpaper_renderer.dart';
import 'package:dayleaf/ui/settings/photo_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../helpers/fakes.dart';

void main() {
  late AppStore store;
  late FakePhotos photos;
  late FakePort port;
  late DailyWallpaperService service;
  late Uint8List png;
  final styles = StyleRepository(languages: const ['en', 'tr']);
  final content = ContentRepository(
    bundle: rootBundle,
    languages: const ['en', 'tr'],
  );
  const settings = UserSettings(
    categoryIds: ['motivation'],
    onboardingComplete: true,
    target: WallpaperTarget.home,
  );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await styles.load();
    await content.load();
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawPaint(Paint()..color = const Color(0xFFFFFFFF));
    png = await WallpaperRenderer.encodePng(
      await recorder.endRecording().toImage(20, 30),
    );
  });

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = AppStore();
    await store.saveSettings(settings);
    photos = FakePhotos();
    port = FakePort();
    service = DailyWallpaperService(
      store: store,
      content: content,
      port: port,
      clock: FixedClock(DateTime(2026, 12, 24, 9)),
      systemLanguage: 'en',
      styles: styles,
      photos: photos,
    );
  });

  test('the photo is drawn, and removing it brings the style back', () async {
    photos.files['a.jpg'] = png;
    Future<ApplyOutcome> run() async =>
        (await service.ensureToday(trigger: ApplyTrigger.background)).outcome;
    expect(await run(), ApplyOutcome.applied);
    await store.saveSettings(settings.withPhoto('a.jpg'));
    expect(await run(), ApplyOutcome.applied);
    expect(await run(), ApplyOutcome.alreadyApplied);
    await store.saveSettings((await store.loadSettings()).withPhoto(null));
    expect(await run(), ApplyOutcome.applied);
    final [plain, photo, again] = port.images;
    expect(photo, isNot(plain));
    expect(again, plain);
  });

  test('a photo that is gone falls back to the style', () async {
    await service.ensureToday(trigger: ApplyTrigger.background);
    await store.saveSettings(settings.withPhoto('gone.jpg'));
    final r = await service.ensureToday(trigger: ApplyTrigger.background);
    expect(r.outcome, ApplyOutcome.applied);
    expect(port.images.last, port.images.first);
  });

  test('other changes keep the photo', () {
    final s = settings.withPhoto('a.jpg').copyWith(twiceDaily: true);
    expect(s.photoId, 'a.jpg');
    expect(UserSettings.fromJson(s.toJson()).photoId, 'a.jpg');
    expect(s.withPhoto(null).photoId, isNull);
    expect(s.withPhoto(null).twiceDaily, isTrue);
  });

  testWidgets('choose, cancel, fail and remove', (tester) async {
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    tester.view.physicalSize = const Size(1080, 2070);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // Before onboarding is done a change draws no wallpaper.
    await store.saveSettings(settings.copyWith(onboardingComplete: false));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceProvider.overrideWithValue(service),
          scheduleDailyProvider.overrideWithValue((_) async {}),
        ],
        child: const DayleafApp(
          locale: Locale('en'),
          home: Scaffold(body: PhotoSheet()),
        ),
      ),
    );
    await settle();

    await tester.tap(find.text('Choose a photo'));
    await settle();
    expect((await store.loadSettings()).photoId, isNull);

    photos.fail = true;
    await tester.tap(find.text('Choose a photo'));
    await settle();
    expect(find.text('The photo could not be opened'), findsOneWidget);

    photos
      ..fail = false
      ..next = 'a.jpg'
      ..files['a.jpg'] = png;
    await tester.tap(find.text('Choose a photo'));
    await settle();
    expect((await store.loadSettings()).photoId, 'a.jpg');
    expect(find.text('Change the photo'), findsOneWidget);
    expect(find.text('The photo could not be opened'), findsNothing);

    await tester.ensureVisible(find.text('Remove'));
    await settle();
    await tester.tap(find.text('Remove'));
    await settle();
    expect((await store.loadSettings()).photoId, isNull);
    expect(photos.files, isEmpty);
  });
}
