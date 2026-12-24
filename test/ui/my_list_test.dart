import 'dart:convert';

import 'package:dayleaf/app/app.dart';
import 'package:dayleaf/app/daily_wallpaper_service.dart';
import 'package:dayleaf/app/providers.dart';
import 'package:dayleaf/core/clock.dart';
import 'package:dayleaf/data/app_store.dart';
import 'package:dayleaf/data/content_repository.dart';
import 'package:dayleaf/domain/my_list.dart';
import 'package:dayleaf/domain/user_settings.dart';
import 'package:dayleaf/platform/file_port.dart';
import 'package:dayleaf/ui/design/components.dart';
import 'package:dayleaf/ui/my_list/my_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../helpers/fakes.dart';

class _Files implements FilePort {
  List<int>? bytes;

  @override
  Future<List<int>?> pickText() async => bytes;
}

void main() {
  late AppStore store;
  late _Files files;
  final content = ContentRepository(
    bundle: rootBundle,
    languages: const ['en', 'tr'],
  );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await content.load();
  });

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    store = AppStore();
    files = _Files();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> show(WidgetTester tester, {double textScale = 1}) async {
    tester.view.physicalSize = const Size(1080, 2070);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await store.saveSettings(const UserSettings(categoryIds: ['motivation']));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceProvider.overrideWithValue(
            DailyWallpaperService(
              store: store,
              content: content,
              port: FakePort(),
              clock: FixedClock(DateTime(2026, 12, 24, 9)),
              systemLanguage: 'en',
            ),
          ),
          filePortProvider.overrideWithValue(files),
        ],
        child: const DayleafApp(locale: Locale('en'), home: MyListScreen()),
      ),
    );
    await settle(tester);
  }

  testWidgets('add, use, edit, delete and undo', (tester) async {
    await show(tester);
    await tester.tap(find.text('Add'));
    await settle(tester);
    // Nothing to save yet.
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.byType(MyListEditor), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, ' serendipity ');
    await tester.enterText(find.byType(TextField).last, 'a happy accident');
    await settle(tester);
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.text('serendipity'), findsOneWidget);
    expect((await store.loadMyList()).single.detail, 'a happy accident');

    await tester.tap(find.byType(InkSwitch));
    await settle(tester);
    expect((await store.loadSettings()).categoryIds, ['motivation', 'my_list']);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'serene');
    await settle(tester);
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect((await store.loadMyList()).single.text, 'serene');

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await settle(tester);
    expect(await store.loadMyList(), isEmpty);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect((await store.loadMyList()).single.text, 'serene');
  });

  testWidgets('import: a file, a cancelled picker, a broken file', (
    tester,
  ) async {
    await show(tester);
    Future<void> import() async {
      await tester.ensureVisible(find.text('Import'));
      await settle(tester);
      await tester.tap(find.text('Import'));
      await settle(tester);
    }

    await import();
    expect(await store.loadMyList(), isEmpty);
    files.bytes = utf8.encode('ağaç,tree\nev,house\nev,home');
    await import();
    expect(find.text('Added: 2 · Skipped: 1'), findsOneWidget);
    expect((await store.loadMyList()).first.text, 'ağaç');
    files.bytes = const [0xff, 0xfe, 0x00, 0xd8];
    await import();
    expect(find.text('The file could not be read'), findsOneWidget);
    expect(await store.loadMyList(), hasLength(2));
  });

  testWidgets('lays out at a large text size', (tester) async {
    await store.saveMyList([
      MyListItem(id: 'my_1', text: 'long ' * 20, detail: 'detail ' * 25),
    ]);
    await show(tester, textScale: 2);
    await tester.ensureVisible(find.byIcon(Icons.edit_outlined));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await settle(tester);
    expect(find.byType(MyListEditor), findsOneWidget);
  });
}
