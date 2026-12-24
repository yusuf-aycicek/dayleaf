import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../core/seeded_random.dart';
import 'layout.dart';
import 'style/layouts.dart';
import 'style/photo_background.dart';
import 'style/style_book.dart';
import 'wallpaper_content.dart';

class RenderedWallpaper {
  RenderedWallpaper(this.image, this.report);

  final ui.Image image;
  final LayoutReport report;

  void dispose() => image.dispose();
}

/// Draws wallpapers with `dart:ui` only (no widgets), so the same code runs
/// in the app and in the background job's engine.
abstract final class WallpaperRenderer {
  static Future<RenderedWallpaper> render({
    required WallpaperContent content,
    required StyleRecipe recipe,
    required int width,
    required int height,
    WallpaperScreen screen = .home,
    ui.Image? photo,
  }) async {
    final size = Size(width.toDouble(), height.toDouble());
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Offset.zero & size);
    final report = paint(
      canvas,
      size,
      content,
      recipe,
      screen: screen,
      photo: photo,
    );
    final picture = recorder.endRecording();
    try {
      return RenderedWallpaper(await picture.toImage(width, height), report);
    } finally {
      picture.dispose();
    }
  }

  /// Background, then layout. The background is seeded by the day, the
  /// category and the recipe: the same day always gives the same picture.
  /// [screen] picks the text area; the background keeps out of it. With a
  /// [photo] the photo is the background, in its own colors.
  static LayoutReport paint(
    Canvas canvas,
    Size size,
    WallpaperContent content,
    StyleRecipe recipe, {
    WallpaperScreen screen = .home,
    ui.Image? photo,
  }) {
    // The lock band is short: when the lock version still does not fit,
    // the body goes too (a dry run decides, on a throwaway canvas).
    if (screen == .lock && content.compact && content.body != null) {
      final dry = ui.PictureRecorder();
      final report = _paint(Canvas(dry), size, content, recipe, screen, photo);
      dry.endRecording().dispose();
      if (report.overflowed) content = content.forLock(keepBody: false);
    }
    return _paint(canvas, size, content, recipe, screen, photo);
  }

  static LayoutReport _paint(
    Canvas canvas,
    Size size,
    WallpaperContent content,
    StyleRecipe recipe,
    WallpaperScreen screen,
    ui.Image? photo,
  ) {
    final background = photo == null
        ? recipe.background
        : PhotoBackground(photo);
    final palette = photo == null ? recipe.palette : PhotoBackground.palette;
    final bg = background.paint(
      canvas,
      size,
      palette,
      SeededRandom.of([
        'background',
        content.day,
        content.categoryId,
        recipe.name,
      ]),
      WallpaperSafeArea.textBox(size, screen: screen),
    );
    return recipe.layout.paint(
      canvas,
      size,
      content,
      palette,
      recipe.fonts,
      bg,
    );
  }

  /// A copy of [wallpaper] with a small app-name label in the bottom-right
  /// corner. Only shared images get it, never the wallpaper itself.
  static Future<ui.Image> withWatermark(
    ui.Image wallpaper,
    String label,
  ) async {
    final w = wallpaper.width.toDouble(), h = wallpaper.height.toDouble();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, w, h));
    canvas.drawImage(wallpaper, Offset.zero, Paint());

    final fontSize = w * 0.026;
    final paragraph =
        (ui.ParagraphBuilder(
                ui.ParagraphStyle(fontFamily: 'Manrope', fontSize: fontSize),
              )
              ..pushStyle(
                ui.TextStyle(
                  color: const Color(0xF2FFFFFF),
                  fontFamily: 'Manrope',
                  fontSize: fontSize,
                  letterSpacing: fontSize * 0.04,
                  fontWeight: FontWeight.w700,
                  fontVariations: [const ui.FontVariation('wght', 700)],
                ),
              )
              ..addText(label))
            .build()
          ..layout(const ui.ParagraphConstraints(width: double.infinity));
    final padX = fontSize * 0.8, padY = fontSize * 0.45, margin = w * 0.04;
    final pill = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        w - margin - paragraph.longestLine - padX * 2,
        h - margin - paragraph.height - padY * 2,
        paragraph.longestLine + padX * 2,
        paragraph.height + padY * 2,
      ),
      Radius.circular(paragraph.height),
    );
    canvas.drawRRect(pill, Paint()..color = const Color(0x66000000));
    canvas.drawParagraph(paragraph, Offset(pill.left + padX, pill.top + padY));
    paragraph.dispose();

    final picture = recorder.endRecording();
    try {
      return await picture.toImage(wallpaper.width, wallpaper.height);
    } finally {
      picture.dispose();
    }
  }

  static Future<Uint8List> encodePng(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }

  /// Raw RGBA bytes: what the Android side copies into a Bitmap without
  /// decoding a PNG.
  static Future<Uint8List> encodeRgba(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    return data!.buffer.asUint8List();
  }
}
