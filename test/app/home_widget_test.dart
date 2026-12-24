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
  late FakeHomeWidget widget;
  late FixedClock clock;
  late DailyWallpaperService service;
  final content = ContentRepository(
    bundle: rootBundle,
    languages: const ['en', 'tr'],
  );

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = AppStore();
    widget = FakeHomeWidget();
    clock = FixedClock(DateTime(2026, 12, 24, 9));
    service = DailyWallpaperService(
      store: store,
      content: content,
      port: FakePort(),
      homeWidget: widget,
      clock: clock,
      systemLanguage: 'tr',
    );
    await store.saveSettings(
      const UserSettings(
        categoryIds: ['english_words'],
        onboardingComplete: true,
      ),
    );
  });

  testWidgets('shows the day in the app language', (tester) async {
    await tester.runAsync(() async {
      final r = await service.ensureToday(trigger: ApplyTrigger.background);
      final shown = widget.shown.last;
      expect(shown.itemId, r.pick!.item.id);
      expect(shown.badge, 'B1 · İngilizce kelime');
      expect(shown.subtitle, isNotEmpty);
      expect(shown.knowLabel, 'Biliyorum');
      expect(shown.canMark, isTrue);
      expect(shown.known, isFalse);
    });
  });

  testWidgets('a tap on the widget reaches the progress once', (tester) async {
    await tester.runAsync(() async {
      final r = await service.ensureToday(trigger: ApplyTrigger.background);
      final id = r.pick!.item.id;
      widget.pending.add(id);
      // Even when the wallpaper is already set.
      final again = await service.ensureToday(trigger: ApplyTrigger.background);
      expect(again.outcome, ApplyOutcome.alreadyApplied);
      expect((await store.loadProgress()).known, {id});
      expect(widget.pending, isEmpty);
      expect(widget.shown.last.known, isTrue);

      // Tomorrow is another word.
      clock.value = DateTime(2026, 12, 25, 9);
      final next = await service.ensureToday(trigger: ApplyTrigger.background);
      expect(next.pick!.item.id, isNot(id));
      expect(widget.shown.last.known, isFalse);
    });
  });

  testWidgets('texts have no "I know this" button', (tester) async {
    await tester.runAsync(() async {
      await store.saveSettings(
        const UserSettings(
          categoryIds: ['git_commands'],
          onboardingComplete: true,
        ),
      );
      await service.ensureToday(trigger: ApplyTrigger.background);
      expect(widget.shown.last.canMark, isFalse);
    });
  });

  testWidgets('a broken widget does not stop the wallpaper', (tester) async {
    await tester.runAsync(() async {
      widget.fail = true;
      final r = await service.ensureToday(trigger: ApplyTrigger.background);
      expect(r.outcome, ApplyOutcome.applied);
    });
  });
}
