import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../widgets/empty_state.dart';
import '../widgets/leaf_grid.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progress = ref.watch(progressProvider).value;
    final library = ref.watch(contentLibraryProvider).value;
    final leaves = <Leaf>[
      if (progress != null && library != null)
        for (final h in progress.history.reversed)
          if (library.findById(h.itemId) case final item?)
            (item: item, day: h.day, styleName: h.styleName),
    ];
    return LeafGrid(
      title: l10n.historyTitle,
      leaves: leaves,
      empty: EmptyState(icon: Icons.history_rounded, text: l10n.historyEmpty),
    );
  }
}
