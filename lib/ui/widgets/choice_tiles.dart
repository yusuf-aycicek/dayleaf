import 'package:flutter/material.dart';

import '../design/components.dart';
import '../design/palette.dart';
import '../theme.dart';

/// A large, accessible selectable card used in the settings sheets.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.multi = false,
    this.color = DayleafPalette.pink,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final bool multi;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    final fg = selected ? DayleafPalette.onAccent : p.ink;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 4),
      child: SelectableCard(
        selected: selected,
        multi: multi,
        color: color,
        onTap: onTap,
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: fg),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppType.sansStyle(
                      16,
                      FontWeight.w700,
                    ).copyWith(color: fg),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: AppType.sansStyle(
                        13,
                        FontWeight.w400,
                      ).copyWith(color: selected ? fg : p.inkSoft),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
