import 'dart:typed_data';

import 'package:wallpaper_bridge/wallpaper_bridge.dart';

/// The user's background photo. The system's photo picker hands over the
/// one chosen photo, so no permission is needed; the app keeps a small
/// copy and never opens the original again.
abstract interface class PhotoPort {
  /// Lets the user choose; the id of the saved copy (which replaces the
  /// earlier one), or null when cancelled.
  Future<String?> pick();

  /// The saved copy, or null when it is gone (a restored backup).
  Future<Uint8List?> read(String id);

  Future<void> clear();
}

class AndroidPhotoPort implements PhotoPort {
  const AndroidPhotoPort();

  @override
  Future<String?> pick() => WallpaperBridge.pickPhoto();

  @override
  Future<Uint8List?> read(String id) => WallpaperBridge.readPhoto(id);

  @override
  Future<void> clear() => WallpaperBridge.clearPhoto();
}
