import 'dart:ui' as ui;

import 'package:dayleaf/rendering/color_math.dart';
import 'package:dayleaf/rendering/layout.dart';
import 'package:dayleaf/rendering/style/photo_background.dart';
import 'package:dayleaf/rendering/wallpaper_renderer.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/samples.dart';
import 'test_fonts.dart';

Future<ui.Image> plain(Color color, int w, int h) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawPaint(Paint()..color = color);
  return recorder.endRecording().toImage(w, h);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('every style reads at WCAG AA on a photo, whatever it shows', (
    tester,
  ) async {
    final photo = (await tester.runAsync(
      () => plain(const Color(0xFFFFFFFF), 40, 30),
    ))!;
    // The synthetic contents at the length limits.
    final contents = stressContents().reversed.take(6).toList();
    const size = Size(1080, 2400);
    for (final r in loadStyleBook().recipes) {
      for (final screen in WallpaperScreen.values) {
        for (final full in contents) {
          final recorder = ui.PictureRecorder();
          final report = WallpaperRenderer.paint(
            Canvas(recorder),
            size,
            screen == .lock ? full.forLock() : full,
            r,
            screen: screen,
            photo: photo,
          );
          recorder.endRecording().dispose();
          final where = '${r.name} ${screen.name} "${full.title}"';
          expect(report.overflowed, isFalse, reason: where);
          for (final t in report.texts) {
            for (final color in t.colors) {
              expect(
                minContrast(color, t.under),
                greaterThanOrEqualTo(minTextContrast),
                reason: '$where: $color',
              );
            }
          }
        }
      }
    }
    photo.dispose();
  });

  testWidgets('a white photo is darkened up to the edges', (tester) async {
    await tester.runAsync(() async {
      final photo = await plain(const Color(0xFFFFFFFF), 40, 30);
      final rendered = await WallpaperRenderer.render(
        content: sampleFor('motivation'),
        recipe: loadStyleBook().recipes.first,
        width: 108,
        height: 240,
        photo: photo,
      );
      final rgba = await WallpaperRenderer.encodeRgba(rendered.image);
      final expected = 255 * (1 - PhotoBackground.shade);
      for (final (x, y) in [(0, 0), (107, 0), (0, 239), (107, 239), (54, 20)]) {
        expect(rgba[(y * 108 + x) * 4], closeTo(expected, 3), reason: '$x,$y');
      }
      rendered.dispose();
      photo.dispose();
    });
  });
}
