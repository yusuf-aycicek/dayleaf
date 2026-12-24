import 'package:dayleaf/domain/user_settings.dart';
import 'package:dayleaf/platform/home_widget_port.dart';
import 'package:dayleaf/platform/photo_port.dart';
import 'package:dayleaf/platform/wallpaper_port.dart';
import 'package:flutter/services.dart';

class FakePort implements WallpaperPort {
  final applied = <(int, int, WallpaperTarget, int)>[];
  final images = <Uint8List>[];
  bool fail = false;

  @override
  Future<(int, int)?> displaySize() async => (360, 800);

  @override
  Future<bool> isSupported() async => true;

  @override
  Future<void> apply(
    Uint8List rgba,
    int width,
    int height,
    WallpaperTarget target,
  ) async {
    if (fail) throw PlatformException(code: 'SET_FAILED');
    applied.add((width, height, target, rgba.length));
    images.add(rgba);
  }
}

class FakePhotos implements PhotoPort {
  /// What the user picks next; null cancels.
  String? next;
  final files = <String, Uint8List>{};
  bool fail = false;

  @override
  Future<String?> pick() async =>
      fail ? throw PlatformException(code: 'READ_FAILED') : next;

  @override
  Future<Uint8List?> read(String id) async => files[id];

  @override
  Future<void> clear() async => files.clear();
}

class FakeHomeWidget implements HomeWidgetPort {
  final shown = <WidgetSnapshot>[];
  final pending = <String>[];
  bool fail = false;

  @override
  Future<void> update(WidgetSnapshot snapshot) async {
    if (fail) throw PlatformException(code: 'WIDGET');
    shown.add(snapshot);
  }

  @override
  Future<List<String>> pendingKnown() async =>
      fail ? throw PlatformException(code: 'WIDGET') : [...pending];

  @override
  Future<void> clearKnown(List<String> ids) async =>
      pending.removeWhere(ids.contains);
}
