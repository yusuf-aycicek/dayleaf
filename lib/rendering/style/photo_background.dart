import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../core/seeded_random.dart';
import '../color_math.dart';
import 'backgrounds.dart';
import 'style_book.dart';

/// The user's photo: cropped to fill the screen, blurred and darkened. It
/// takes the place of a recipe's background and colors; the recipe keeps
/// its layout and fonts.
class PhotoBackground extends StyleBackground {
  const PhotoBackground(this.photo);

  final ui.Image photo;

  /// How much of the black layer covers the photo. Together with
  /// [palette] every text reaches 4.5:1 even on a pure white photo.
  static const double shade = 0.66;

  static const _black = Color(0xFF000000);
  static const _white = Color(0xFFFFFFFF);

  static const palette = Palette(
    id: 'photo',
    ground: Color(0xFF161513),
    paper: Color(0xFF161513),
    ink: _white,
    muted: Color(0xFFE2DDD4),
    accent: Color(0xFFFFD23F),
    accent2: Color(0xFFFF5C8A),
    decor: Color(0xFFE2DDD4),
  );

  @override
  String get id => 'photo';

  @override
  BackgroundResult paint(
    Canvas canvas,
    Size size,
    Palette p,
    SeededRandom r,
    Rect textBox,
  ) {
    final sigma = size.width * 0.018;
    final source = Size(photo.width.toDouble(), photo.height.toDouble());
    // Drawn a little larger than the screen, so the soft edge that the blur
    // gives the picture stays outside.
    final target = (Offset.zero & size).inflate(sigma * 3);
    final fit = applyBoxFit(BoxFit.cover, source, target.size);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = p.ground)
      ..drawImageRect(
        photo,
        Alignment.center.inscribe(fit.source, Offset.zero & source),
        target,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..imageFilter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      )
      ..drawRect(
        Offset.zero & size,
        Paint()..color = _black.withValues(alpha: shade),
      )
      ..restore();
    return BackgroundResult(
      // The darkest and the lightest a photo can become.
      under: [_black, blend(_black, _white, shade)],
      contentBox: textBox,
    );
  }
}
