import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/progress.dart';
import '../../l10n/gen/app_localizations.dart';
import '../widgets/empty_state.dart';
import '../widgets/leaf_grid.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progress = ref.watch(progressProvider).value;
    final library = ref.watch(contentLibraryProvider).value;
    // The last day each item was shown, with that day's style.
    final lastSeen = <String, HistoryEntry>{
      for (final h in progress?.history ?? const <HistoryEntry>[]) h.itemId: h,
    };
    final leaves = <Leaf>[
      if (progress != null && library != null)
        for (final id in progress.favorites)
          if (library.findById(id) case final item?)
            (
              item: item,
              day: lastSeen[id]?.day,
              styleName: lastSeen[id]?.styleName,
            ),
    ]..sort((a, b) => (b.day ?? 0).compareTo(a.day ?? 0));
    return LeafGrid(
      title: l10n.favoritesTitle,
      leaves: leaves,
      empty: EmptyState(
        icon: Icons.favorite_border_rounded,
        text: l10n.favoritesEmpty,
      ),
    );
  }
}
