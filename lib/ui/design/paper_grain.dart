import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'palette.dart';

/// A very light print grain laid over every screen.
///
/// Fixed random specks (the same seed every time, so screenshots and
/// goldens are stable) drawn with a multiply blend at low opacity. It is
/// painted once into its own layer and ignores touches.
class PaperGrain extends StatelessWidget {
  const PaperGrain({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(painter: _GrainPainter(dark: p.isDark)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GrainPainter extends CustomPainter {
  _GrainPainter({required this.dark});

  final bool dark;

  /// One speck per this many square logical pixels.
  static const double _density = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final count = (size.width * size.height / _density).round();
    if (count <= 0) return;
    final random = math.Random(20261130);
    final points = Float32List(count * 2);
    for (var i = 0; i < count; i++) {
      points[i * 2] = random.nextDouble() * size.width;
      points[i * 2 + 1] = random.nextDouble() * size.height;
    }
    final paint = Paint()
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.square
      // Multiply darkens the paper like ink; on the dark theme the specks
      // are light and use screen instead, which multiply could not show.
      ..blendMode = dark ? BlendMode.screen : BlendMode.multiply
      ..color = dark
          ? const Color(0xFFF2EDE4).withValues(alpha: 0.035)
          : const Color(0xFF3A342A).withValues(alpha: 0.07);
    canvas.drawRawPoints(ui.PointMode.points, points, paint);
  }

  @override
  bool shouldRepaint(_GrainPainter old) => old.dark != dark;
}
