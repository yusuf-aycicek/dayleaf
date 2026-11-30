import 'package:dayleaf/data/content_models.dart';
import 'package:dayleaf/ui/design/palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('contrast ratio matches known WCAG values', () {
    expect(contrastRatio(Colors.black, Colors.white), closeTo(21, 0.01));
    expect(contrastRatio(Colors.white, Colors.white), closeTo(1, 0.01));
  });

  for (final p in [DayleafPalette.light, DayleafPalette.dark]) {
    test('every text colour reaches 4.5:1 (${p.brightness.name})', () {
      final pairs = <String, (Color, Color)>{
        'ink on paper': (p.ink, p.paper),
        'ink on card': (p.ink, p.card),
        'secondary on paper': (p.inkSoft, p.paper),
        'secondary on card': (p.inkSoft, p.card),
        'paper on ink (button, About card)': (p.onInk, p.ink),
        'text on pink': (DayleafPalette.onAccent, DayleafPalette.pink),
        'text on yellow': (DayleafPalette.onAccent, DayleafPalette.yellow),
        'text on light blue': (
          DayleafPalette.onAccent,
          DayleafPalette.lightBlue,
        ),
        for (final g in CategoryGroup.values)
          'text on ${g.name} cards': (
            DayleafPalette.onAccent,
            DayleafPalette.groupColor(g),
          ),
      };
      for (final MapEntry(key: name, value: (fg, bg)) in pairs.entries) {
        expect(contrastRatio(fg, bg), greaterThanOrEqualTo(4.5), reason: name);
      }
    });
  }

  test('the blue accent stays decorative: it cannot carry text', () {
    // Documented in DayleafPalette: blue is for shapes only.
    expect(
      contrastRatio(DayleafPalette.onAccent, DayleafPalette.blue),
      lessThan(4.5),
    );
    expect(contrastRatio(Colors.white, DayleafPalette.blue), lessThan(4.5));
  });
}
