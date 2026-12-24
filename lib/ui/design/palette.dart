import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/content_models.dart';

/// The app's colours ("cream paper and print ink"). Light and dark share
/// the accents; only paper, ink and the shadow colour change.
///
/// Contrast (WCAG): every text colour below is used only on grounds where
/// it reaches 4.5:1, which `test/ui/palette_test.dart` checks. The blue
/// accent ([blue]) reaches about 4.2:1 with both black and white text, so
/// it never carries text: it is used for shapes only.
@immutable
class DayleafPalette extends ThemeExtension<DayleafPalette> {
  const DayleafPalette({
    required this.brightness,
    required this.paper,
    required this.card,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.hardShadow,
    required this.buttonShadow,
    required this.onInk,
  });

  static const Color pink = Color(0xFFFF5C8A);
  static const Color blue = Color(0xFF3D7DD8);
  static const Color lightBlue = Color(0xFF6FA0E6);
  static const Color yellow = Color(0xFFFFD23F);

  /// Pink printed at half strength on the cream paper; the fourth group
  /// colour, because [blue] cannot carry text.
  static const Color pinkTint = Color(0xFFF9A6BB);

  /// Text on any accent fill, in both themes.
  static const Color onAccent = Color(0xFF1A1A1A);

  static const light = DayleafPalette(
    brightness: Brightness.light,
    paper: Color(0xFFF2EDE4),
    card: Color(0xFFF7F3EC),
    ink: Color(0xFF1A1A1A),
    inkSoft: Color(0xFF57534A),
    line: Color(0xFF1A1A1A),
    hardShadow: Color(0xFF1A1A1A),
    buttonShadow: pink,
    onInk: Color(0xFFF2EDE4),
  );

  static const dark = DayleafPalette(
    brightness: Brightness.dark,
    paper: Color(0xFF161513),
    card: Color(0xFF201E1B),
    ink: Color(0xFFF2EDE4),
    inkSoft: Color(0xFFB9B2A6),
    line: Color(0xFFF2EDE4),
    hardShadow: pink,
    buttonShadow: pink,
    onInk: Color(0xFF161513),
  );

  final Brightness brightness;

  /// Screen ground.
  final Color paper;

  /// Unselected cards, a shade off the paper.
  final Color card;

  /// Text, borders and the primary button.
  final Color ink;

  /// Secondary text.
  final Color inkSoft;

  /// Borders and dividers.
  final Color line;

  /// The 4 px offset shadow under selected cards.
  final Color hardShadow;

  /// The 4 px offset shadow under primary buttons and previews.
  final Color buttonShadow;

  /// Text on [ink] (the primary button, the About card).
  final Color onInk;

  bool get isDark => brightness == Brightness.dark;

  static DayleafPalette of(BuildContext context) =>
      Theme.of(context).extension<DayleafPalette>() ?? light;

  /// The fill of a selected card in [group].
  static Color groupColor(CategoryGroup group) => switch (group) {
    CategoryGroup.languages => pink,
    CategoryGroup.software => lightBlue,
    CategoryGroup.knowledge => yellow,
    CategoryGroup.mind => pinkTint,
    CategoryGroup.mine => yellow,
  };

  @override
  DayleafPalette copyWith() => this;

  @override
  DayleafPalette lerp(DayleafPalette? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

/// WCAG relative luminance and contrast ratio.
double relativeLuminance(Color c) {
  double channel(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}
