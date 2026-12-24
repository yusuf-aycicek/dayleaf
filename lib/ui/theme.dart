import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design/palette.dart';

/// Typography: Bricolage Grotesque for headings (800) and body (400-500),
/// JetBrains Mono for small labels and counters. Both are variable fonts,
/// so the weight is set on the "wght" axis as well.
abstract final class AppType {
  static const String sans = 'BricolageGrotesque';
  static const String mono = 'JetBrainsMono';

  static TextStyle sansStyle(
    double size,
    FontWeight weight, {
    double? height,
  }) => TextStyle(
    fontFamily: sans,
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
    height: height,
  );

  /// Big screen titles ("Bugün", "Ayarlar").
  static TextStyle display(double size) => sansStyle(
    size,
    FontWeight.w800,
    height: 1.05,
  ).copyWith(letterSpacing: -size * 0.02);

  /// Small labels, the step counter and dates.
  static TextStyle monoStyle(
    double size, {
    FontWeight weight = FontWeight.w500,
  }) => TextStyle(
    fontFamily: mono,
    fontSize: size,
    fontWeight: weight,
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
    letterSpacing: size * 0.04,
    height: 1.3,
  );
}

/// Light and dark themes built from [DayleafPalette].
abstract final class AppTheme {
  static const String fontFamily = AppType.sans;

  static ThemeData light() => _build(DayleafPalette.light);
  static ThemeData dark() => _build(DayleafPalette.dark);

  static ThemeData _build(DayleafPalette p) {
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.ink,
      onPrimary: p.onInk,
      secondary: DayleafPalette.pink,
      onSecondary: DayleafPalette.onAccent,
      tertiary: DayleafPalette.yellow,
      onTertiary: DayleafPalette.onAccent,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: p.paper,
      onSurface: p.ink,
      onSurfaceVariant: p.inkSoft,
      surfaceContainerLowest: p.paper,
      surfaceContainerLow: p.card,
      surfaceContainer: p.card,
      surfaceContainerHigh: p.card,
      surfaceContainerHighest: p.card,
      secondaryContainer: DayleafPalette.pink,
      onSecondaryContainer: DayleafPalette.onAccent,
      outline: p.line,
      outlineVariant: p.inkSoft.withValues(alpha: 0.4),
      inverseSurface: p.ink,
      onInverseSurface: p.onInk,
    );
    TextStyle s(double size, FontWeight w, [double? h]) =>
        AppType.sansStyle(size, w, height: h).copyWith(color: p.ink);
    final text = TextTheme(
      displaySmall: AppType.display(36).copyWith(color: p.ink),
      headlineLarge: AppType.display(32).copyWith(color: p.ink),
      headlineMedium: AppType.display(28).copyWith(color: p.ink),
      headlineSmall: AppType.display(24).copyWith(color: p.ink),
      titleLarge: s(20, FontWeight.w800, 1.15),
      titleMedium: s(16, FontWeight.w700, 1.2),
      titleSmall: s(14, FontWeight.w700, 1.2),
      bodyLarge: s(16, FontWeight.w400, 1.35),
      bodyMedium: s(14, FontWeight.w400, 1.35),
      bodySmall: s(12, FontWeight.w500, 1.3),
      labelLarge: s(15, FontWeight.w700, 1.1),
      labelMedium: s(13, FontWeight.w600, 1.1),
      labelSmall: s(11, FontWeight.w600, 1.1),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: p.line, width: 1.5),
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      fontFamily: AppType.sans,
      textTheme: text,
      // The print grain is laid over every route (see PaperGrain).
      scaffoldBackgroundColor: p.paper,
      canvasColor: p.paper,
      dividerColor: p.line.withValues(alpha: 0.25),
      dividerTheme: DividerThemeData(
        color: p.line.withValues(alpha: 0.25),
        thickness: 1,
        space: 1,
      ),
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: p.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        // The bar is transparent, so Flutter cannot tell what is behind it.
        systemOverlayStyle: p.brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        titleTextStyle: s(18, FontWeight.w800),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: p.card,
        margin: EdgeInsets.zero,
        shape: shape,
        clipBehavior: Clip.antiAlias,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.paper,
        modalBackgroundColor: p.paper,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: p.ink,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          side: BorderSide(color: p.line, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.paper,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: s(14, FontWeight.w500).copyWith(color: p.onInk),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.ink),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.ink,
          foregroundColor: p.onInk,
          minimumSize: const Size(64, 48),
          textStyle: text.labelLarge,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          minimumSize: const Size(64, 48),
          side: BorderSide(color: p.line, width: 1.5),
          textStyle: text.labelLarge,
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.ink,
          textStyle: text.labelLarge,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.ink,
        textColor: p.ink,
        subtitleTextStyle: text.bodyMedium?.copyWith(color: p.inkSoft),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.ink : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(p.onInk),
        side: BorderSide(color: p.line, width: 1.5),
      ),
    );
  }
}
