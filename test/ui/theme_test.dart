import 'package:dayleaf/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('status bar icons contrast with the paper', () {
    Brightness? icons(ThemeData t) =>
        t.appBarTheme.systemOverlayStyle?.statusBarIconBrightness;
    expect(icons(AppTheme.light()), Brightness.dark);
    expect(icons(AppTheme.dark()), Brightness.light);
  });
}
