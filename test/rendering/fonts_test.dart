import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dayleaf/rendering/style/fonts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_fonts.dart';

/// Code points a font maps to glyphs (cmap formats 4 and 12).
Set<int> cmapCodePoints(Uint8List bytes) {
  final d = ByteData.sublistView(bytes);
  final tables = d.getUint16(4);
  int? cmap;
  for (var i = 0; i < tables; i++) {
    final rec = 12 + i * 16;
    if (String.fromCharCodes(bytes.sublist(rec, rec + 4)) == 'cmap') {
      cmap = d.getUint32(rec + 8);
    }
  }
  final out = <int>{};
  if (cmap == null) return out;
  final n = d.getUint16(cmap + 2);
  for (var i = 0; i < n; i++) {
    final sub = cmap + d.getUint32(cmap + 4 + i * 8 + 4);
    switch (d.getUint16(sub)) {
      case 4:
        final segs = d.getUint16(sub + 6) ~/ 2;
        final ends = sub + 14, starts = ends + segs * 2 + 2;
        final deltas = starts + segs * 2, offsets = deltas + segs * 2;
        for (var s = 0; s < segs; s++) {
          final end = d.getUint16(ends + s * 2);
          final start = d.getUint16(starts + s * 2);
          final delta = d.getInt16(deltas + s * 2);
          final ro = d.getUint16(offsets + s * 2);
          for (var c = start; c <= end && c != 0xFFFF; c++) {
            var glyph = 0;
            if (ro == 0) {
              glyph = (c + delta) & 0xFFFF;
            } else {
              final at = offsets + s * 2 + ro + (c - start) * 2;
              glyph = d.getUint16(at);
              if (glyph != 0) glyph = (glyph + delta) & 0xFFFF;
            }
            if (glyph != 0) out.add(c);
          }
        }
      case 12:
        final groups = d.getUint32(sub + 12);
        for (var g = 0; g < groups; g++) {
          final at = sub + 16 + g * 12;
          final start = d.getUint32(at), end = d.getUint32(at + 4);
          for (var c = start; c <= end && c < 0x30000; c++) {
            out.add(c);
          }
        }
    }
  }
  return out;
}

void main() {
  final fonts = pubspecFonts();

  test('every bundled family is declared in pubspec.yaml with a license', () {
    expect(fonts.keys.toSet(), BundledFonts.families);
    for (final (_, file) in BundledFonts.licenses) {
      expect(File('assets/fonts/$file').existsSync(), isTrue, reason: file);
    }
    expect(BundledFonts.licenses, hasLength(BundledFonts.families.length));
  });

  const turkish = 'ÇçĞğİıÖöŞşÜü';
  const punctuation = '·’“”–—';
  for (final MapEntry(key: family, value: paths) in fonts.entries) {
    for (final path in paths) {
      test('$family ($path) has Turkish letters and the punctuation used', () {
        final cps = cmapCodePoints(File(path).readAsBytesSync());
        final missing = [
          for (final r in '$turkish$punctuation'.runes)
            if (!cps.contains(r)) String.fromCharCode(r),
        ];
        expect(missing, isEmpty, reason: '$path lacks ${missing.join()}');
      });
    }
  }

  // Every Latin letter and punctuation mark the content (all languages) and
  // the interface use. Pronunciations, Greek letters and maths symbols in
  // formulas are drawn by the fallback font.
  final used = usedCharacters();
  for (final MapEntry(key: family, value: paths) in fonts.entries) {
    for (final path in paths) {
      test('$family ($path) has every letter of every app language', () {
        final cps = cmapCodePoints(File(path).readAsBytesSync());
        final missing = [
          for (final r in used)
            if (!cps.contains(r)) String.fromCharCode(r),
        ];
        expect(missing, isEmpty, reason: '$path lacks ${missing.join()}');
      });
    }
  }

  test('the fallback font covers every pronunciation in the content', () {
    final ipa = {
      for (final m in RegExp(r'"ipa": "([^"]*)"').allMatches(
        File('assets/content/english_words.json').readAsStringSync(),
      ))
        ...m.group(1)!.runes,
    };
    expect(ipa, isNotEmpty);
    for (final path in fonts[BundledFonts.gentium]!) {
      final cps = cmapCodePoints(File(path).readAsBytesSync());
      final missing = [
        for (final r in ipa)
          if (!cps.contains(r)) String.fromCharCode(r),
      ];
      expect(missing, isEmpty, reason: '$path lacks ${missing.join()}');
    }
  });
}

bool _latinOrPunctuation(int r) =>
    (r >= 0xC0 && r <= 0x24F && r != 0xD7 && r != 0xF7) ||
    (r >= 0x1E00 && r <= 0x1EFF) ||
    (r >= 0x2010 && r <= 0x205E) ||
    const {0xA1, 0xAA, 0xAB, 0xB7, 0xBA, 0xBB, 0xBF}.contains(r);

/// Latin letters and punctuation beyond ASCII in the content files, the ARB files and the style
/// names, leaving out the `ipa` fields.
Set<int> usedCharacters() {
  final out = <int>{};
  void walk(Object? value, String? key) {
    switch (value) {
      case final String s when key != 'ipa':
        out.addAll(s.runes.where(_latinOrPunctuation));
      case final Map<String, Object?> m:
        m.forEach((k, v) => walk(v, k));
      case final List<Object?> l:
        for (final v in l) {
          walk(v, key);
        }
    }
  }

  final files =
      [
        ...Directory('assets/content').listSync(),
        ...Directory('lib/l10n').listSync(),
        File('assets/styles/recipes.json'),
      ].whereType<File>().where(
        (f) => f.path.endsWith('.json') || f.path.endsWith('.arb'),
      );
  for (final f in files) {
    walk(jsonDecode(f.readAsStringSync()), null);
  }
  return out;
}
