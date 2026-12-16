// Render-time benchmark for every style recipe. Not part of the test suite
// (it lives outside test/ so CI never runs it). Run it on a quiet machine:
//
//   flutter test --no-pub tools/bench/render_bench_test.dart
//
// For each recipe it renders a 1080x2400 home wallpaper several times and
// prints the median time to record the drawing (background + layout) and to
// rasterize it, slowest first. `flutter test` rasterizes on the CPU, so the
// absolute numbers are higher than on a phone; the ranking is what matters.

import 'dart:ui' as ui;

import 'package:dayleaf/rendering/style/style_book.dart';
import 'package:dayleaf/rendering/wallpaper_renderer.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/helpers/samples.dart';
import '../../test/rendering/test_fonts.dart';

const runs = 7;
const size = Size(1080, 2400);

double median(List<int> us) {
  final s = [...us]..sort();
  return s[s.length ~/ 2] / 1000;
}

void main() {
  setUpAll(loadAppFonts);

  test('render time per recipe', () async {
    final book = loadStyleBook();
    final rows = <(String, double, double)>[];
    for (final StyleRecipe r in book.recipes) {
      final content = sampleFor(r.family.fits.first);
      final paintUs = <int>[], rasterUs = <int>[];
      for (var i = 0; i <= runs; i++) {
        final sw = Stopwatch()..start();
        final recorder = ui.PictureRecorder();
        WallpaperRenderer.paint(
          Canvas(recorder, Offset.zero & size),
          size,
          content,
          r,
        );
        final picture = recorder.endRecording();
        final painted = sw.elapsedMicroseconds;
        final image = await picture.toImage(
          size.width.toInt(),
          size.height.toInt(),
        );
        // Force the raster work to finish, as the wallpaper job does.
        await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        final total = sw.elapsedMicroseconds;
        image.dispose();
        picture.dispose();
        if (i == 0) continue; // warm-up
        paintUs.add(painted);
        rasterUs.add(total - painted);
      }
      rows.add((r.name, median(paintUs), median(rasterUs)));
    }
    rows.sort((a, b) => (b.$2 + b.$3).compareTo(a.$2 + a.$3));
    final out = StringBuffer('recipe, record ms, raster ms, total ms\n');
    for (final (name, p, ra) in rows) {
      out.writeln(
        '$name, ${p.toStringAsFixed(1)}, ${ra.toStringAsFixed(1)}, '
        '${(p + ra).toStringAsFixed(1)}',
      );
    }
    // ignore: avoid_print
    print(out);
  }, timeout: const Timeout(Duration(minutes: 10)));
}
