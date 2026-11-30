import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../favorites/favorites_screen.dart';
import '../history/history_screen.dart';
import '../settings/settings_screen.dart';
import '../theme.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [
          TodayScreen(),
          HistoryScreen(),
          FavoritesScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: InkTabBar(
        selected: _tab,
        onSelected: (i) => setState(() => _tab = i),
        tabs: [
          (Icons.wallpaper_rounded, l10n.homeTitle),
          (Icons.history_rounded, l10n.historyTitle),
          (Icons.favorite_rounded, l10n.favoritesTitle),
          (Icons.tune_rounded, l10n.settingsTitle),
        ],
      ),
    );
  }
}

/// The bottom tabs: a 1.5 px ink line on top, icon and label, the active
/// icon in a pink pill.
class InkTabBar extends StatelessWidget {
  const InkTabBar({
    super.key,
    required this.selected,
    required this.onSelected,
    required this.tabs,
  });

  final int selected;
  final ValueChanged<int> onSelected;
  final List<(IconData, String)> tabs;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.paper,
        border: Border(
          top: BorderSide(color: p.line, width: kInkBorder),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: _Tab(
                    icon: tabs[i].$1,
                    label: tabs[i].$2,
                    active: i == selected,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 56,
                height: 30,
                decoration: BoxDecoration(
                  color: active ? DayleafPalette.pink : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: active ? p.line : Colors.transparent,
                    width: kInkBorder,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: active ? DayleafPalette.onAccent : p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.sansStyle(
                  12,
                  active ? FontWeight.w800 : FontWeight.w500,
                ).copyWith(color: active ? p.ink : p.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
