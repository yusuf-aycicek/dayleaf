import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wallpaper_bridge/wallpaper_bridge.dart';

/// Files the user picks in the system's own picker: no storage permission.
abstract interface class FilePort {
  /// The bytes of a text or CSV file, or null when the user backed out.
  Future<List<int>?> pickText();
}

class AndroidFilePort implements FilePort {
  const AndroidFilePort();

  @override
  Future<List<int>?> pickText() => WallpaperBridge.pickText();
}

/// Overridden in tests.
final filePortProvider = Provider<FilePort>((ref) => const AndroidFilePort());
