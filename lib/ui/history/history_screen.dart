import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../l10n/gen/app_localizations.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../theme.dart';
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
      empty: EmptyState(
        icon: Icons.history_rounded,
        title: l10n.historyEmptyTitle,
        text: l10n.historyEmpty,
        art: const _SampleLeaves(),
      ),
    );
  }
}

/// Two tilted leaves: an empty one behind and, in front, what a page of
/// the history looks like (a motivation leaf), marked as a sample.
class _SampleLeaves extends ConsumerWidget {
  const _SampleLeaves();

  static const double _width = 132;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final size = ref.watch(displaySizeProvider).value ?? (1080, 2400);
    final height = _width * size.$2 / size.$1;
    // Not today's pick: asking for it would record it in the history.
    final library = ref.watch(contentLibraryProvider).value;
    final sample = switch (library?.itemsOf('motivation')) {
      final items? when items.isNotEmpty => (
        itemId: items.first.id,
        day: dayIndexOf(ref.read(serviceProvider).clock.now()),
        styleName: null,
      ),
      _ => null,
    };
    final bytes = sample == null
        ? null
        : ref.watch(thumbnailProvider(sample)).value;

    Widget leaf(Widget child) => Container(
      width: _width,
      height: height,
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.line, width: kInkBorder),
        boxShadow: [BoxShadow(color: p.hardShadow, offset: const Offset(4, 4))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14 - kInkBorder),
        child: child,
      ),
    );

    return ExcludeSemantics(
      child: SizedBox(
        width: _width * 1.9,
        height: height + 24,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: const Offset(_width * 0.42, 6),
              child: Transform.rotate(
                angle: 7 * math.pi / 180,
                child: leaf(
                  Center(
                    child: Icon(
                      Icons.add_rounded,
                      size: 32,
                      color: p.line.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(-_width * 0.28, 0),
              child: Transform.rotate(
                angle: -5 * math.pi / 180,
                child: Stack(
                  children: [
                    leaf(
                      bytes == null
                          ? const SizedBox.expand()
                          : Image.memory(
                              bytes,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            ),
                    ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: InkBox(
                        color: DayleafPalette.yellow,
                        radius: 8,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        child: Text(
                          l10n.historySample,
                          style: AppType.sansStyle(
                            11,
                            FontWeight.w800,
                          ).copyWith(color: DayleafPalette.onAccent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
