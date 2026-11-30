import 'package:flutter/painting.dart';

/// Which screen a wallpaper is drawn for. The two have different system
/// UI on top, so the text goes in a different place on each.
enum WallpaperScreen { home, lock }

/// Where text may go on a wallpaper, as fractions of the screen.
///
/// Measured with `uiautomator dump` on the Pixel 7 emulator (Android 14,
/// 1080x2400):
///
/// - **Home:** the app icons start at about 65% of the height. Text stays
///   in the 30–62% band.
/// - **Lock:** with no notifications, Android 13+ draws a large clock in
///   the middle (34–65%) and the date under it (down to 72%). At the bottom
///   are the lock icon (84–92%) and the hint text and shortcuts (91–97%).
///   Text stays between them, 74–83.5%. With notifications the clock moves
///   to the top and the notifications cover the middle; nothing can avoid
///   those.
abstract final class WallpaperSafeArea {
  static const double side = 0.08;

  static const double homeTop = 0.30;
  static const double homeBottom = 0.62;

  static const double lockTop = 0.74;
  static const double lockBottom = 0.835;

  static Rect textBox(Size size, {WallpaperScreen screen = .home}) {
    final (top, bottom) = switch (screen) {
      .home => (homeTop, homeBottom),
      .lock => (lockTop, lockBottom),
    };
    return Rect.fromLTRB(
      size.width * side,
      size.height * top,
      size.width * (1 - side),
      size.height * bottom,
    );
  }
}

/// Minimum WCAG contrast for every text on a wallpaper (normal-text AA).
const double minTextContrast = 4.5;
