import 'package:flutter/material.dart';

import '../design/components.dart';
import '../design/palette.dart';
import '../theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.text,
    this.title,
    this.art,
  });

  final IconData icon;
  final String text;
  final String? title;

  /// Shown instead of the icon (a sample picture).
  final Widget? art;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            art ??
                InkBox(
                  color: DayleafPalette.yellow,
                  shadow: p.hardShadow,
                  radius: 16,
                  padding: const EdgeInsets.all(16),
                  child: Icon(icon, size: 36, color: DayleafPalette.onAccent),
                ),
            const SizedBox(height: 18),
            if (title != null) ...[
              Text(
                title!,
                textAlign: TextAlign.center,
                style: AppType.sansStyle(
                  20,
                  FontWeight.w800,
                  height: 1.2,
                ).copyWith(color: p.ink),
              ),
              const SizedBox(height: 8),
            ],
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppType.sansStyle(
                16,
                FontWeight.w500,
                height: 1.4,
              ).copyWith(color: p.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}
