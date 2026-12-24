import 'package:wallpaper_bridge/wallpaper_bridge.dart';

/// What the home screen widget shows, already in the app's language.
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.itemId,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.canMark,
    required this.known,
    required this.knowLabel,
  });

  final String itemId;

  /// "B1 · English word".
  final String badge;
  final String title;
  final String? subtitle;

  /// Whether the "I know this" button is shown, and whether it is on.
  final bool canMark;
  final bool known;
  final String knowLabel;

  Map<String, Object?> toMap() => {
    'itemId': itemId,
    'badge': badge,
    'title': title,
    'subtitle': subtitle,
    'canMark': canMark,
    'known': known,
    'knowLabel': knowLabel,
  };
}

/// The home screen widget. It never chooses content: the app pushes a
/// snapshot and collects the marks made on the widget.
abstract interface class HomeWidgetPort {
  Future<void> update(WidgetSnapshot snapshot);

  /// Items marked "I know this" on the widget since [clearKnown].
  Future<List<String>> pendingKnown();

  Future<void> clearKnown(List<String> ids);
}

class AndroidHomeWidgetPort implements HomeWidgetPort {
  const AndroidHomeWidgetPort();

  @override
  Future<void> update(WidgetSnapshot snapshot) =>
      WallpaperBridge.updateWidget(snapshot.toMap());

  @override
  Future<List<String>> pendingKnown() => WallpaperBridge.pendingKnown();

  @override
  Future<void> clearKnown(List<String> ids) => WallpaperBridge.clearKnown(ids);
}
