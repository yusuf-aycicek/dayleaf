import 'package:flutter/services.dart';

/// Thin Dart side of the Android plugin. The app talks to it through
/// `lib/platform/wallpaper_port.dart`, never directly.
abstract final class WallpaperBridge {
  static const MethodChannel channel = MethodChannel(
    'com.yusufaycicek.dayleaf/wallpaper',
  );

  /// Physical portrait size of the default display, in pixels.
  static Future<(int, int)?> displaySize() async {
    final map = await channel.invokeMapMethod<String, int>('displaySize');
    final w = map?['width'], h = map?['height'];
    return w == null || h == null ? null : (w, h);
  }

  /// False on devices or profiles where apps may not change the wallpaper.
  static Future<bool> isSupported() async =>
      await channel.invokeMethod<bool>('isSupported') ?? false;

  /// [target] is `lock`, `home` or `both`. [rgba] must hold width*height*4
  /// bytes in R, G, B, A order.
  static Future<void> setWallpaper({
    required Uint8List rgba,
    required int width,
    required int height,
    required String target,
  }) => channel.invokeMethod<bool>('setWallpaper', {
    'rgba': rgba,
    'width': width,
    'height': height,
    'target': target,
  });

  /// Opens the system file picker for a text file; null when cancelled.
  static Future<Uint8List?> pickText() =>
      channel.invokeMethod<Uint8List>('pickText');

  /// Opens the system photo picker and saves a small copy of the chosen
  /// photo in place of the earlier one; its id, or null when cancelled.
  static Future<String?> pickPhoto() =>
      channel.invokeMethod<String>('pickPhoto');

  static Future<Uint8List?> readPhoto(String id) =>
      channel.invokeMethod<Uint8List>('readPhoto', id);

  static Future<void> clearPhoto() => channel.invokeMethod<void>('clearPhoto');

  /// Tells the Quick Settings tile's job that it can end.
  static Future<void> newLeafDone({required bool ok}) =>
      channel.invokeMethod<void>('newLeafDone', ok);

  /// Stores and shows [snapshot] on the home screen widget.
  static Future<void> updateWidget(Map<String, Object?> snapshot) =>
      channel.invokeMethod<void>('updateWidget', snapshot);

  /// Item ids marked "I know this" on the widget and not yet cleared.
  static Future<List<String>> pendingKnown() async =>
      await channel.invokeListMethod<String>('pendingKnown') ?? const [];

  static Future<void> clearKnown(List<String> ids) =>
      channel.invokeMethod<void>('clearKnown', ids);
}
