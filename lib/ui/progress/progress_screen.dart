import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../domain/progress_stats.dart';
import '../../l10n/gen/app_localizations.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../theme.dart';

/// The three totals on the Today screen; opens the progress screen.
class ProgressCard extends ConsumerWidget {
  const ProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final stats = ref.watch(progressStatsProvider).value;
    if (stats == null) return const SizedBox.shrink();
    return InkBox(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.5),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ProgressScreen()),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: MonoText(
                        l10n.progressTitle,
                        size: 12,
                        weight: FontWeight.w700,
                        upper: true,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: p.ink),
                  ],
                ),
                const SizedBox(height: 8),
                ProgressTotals(stats: stats),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Streak, leaves shown and words learned, side by side.
class ProgressTotals extends StatelessWidget {
  const ProgressTotals({super.key, required this.stats, this.size = 28});

  final ProgressStats stats;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    Widget total(int n, String label) => Expanded(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$n',
                style: AppType.display(size).copyWith(color: p.ink),
              ),
            ),
            Text(
              label,
              style: AppType.sansStyle(
                12.5,
                FontWeight.w500,
                height: 1.25,
              ).copyWith(color: p.inkSoft),
            ),
          ],
        ),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        total(stats.streak, l10n.progressStreak(stats.streak)),
        const SizedBox(width: 10),
        total(stats.shown, l10n.progressShown(stats.shown)),
        const SizedBox(width: 10),
        total(stats.learned, l10n.progressLearned(stats.learned)),
      ],
    );
  }
}

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final stats = ref.watch(progressStatsProvider).value;
    final soft = AppType.sansStyle(
      13,
      FontWeight.w400,
    ).copyWith(color: p.inkSoft);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.progressTitle)),
      body: SafeArea(
        child: stats == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  InkBox(
                    padding: const EdgeInsets.all(16),
                    child: ProgressTotals(stats: stats, size: 38),
                  ),
                  GroupLabel(l10n.progressWeeks),
                  InkBox(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(child: HeatMap(weeks: stats.weeks)),
                        const SizedBox(height: 12),
                        Text(
                          l10n.progressWeeksSummary(stats.activeDays),
                          style: AppType.sansStyle(
                            14,
                            FontWeight.w600,
                          ).copyWith(color: p.ink),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 16,
                          runSpacing: 6,
                          children: [
                            for (final (activity, label) in [
                              (DayActivity.none, l10n.progressLegendNone),
                              (DayActivity.leaf, l10n.progressLegendLeaf),
                              (DayActivity.marked, l10n.progressLegendMark),
                            ])
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox.square(
                                    dimension: 14,
                                    child: _Cell(activity),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(child: Text(label, style: soft)),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.progressHint(l10n.iKnowThis, l10n.showAgain),
                    style: soft,
                  ),
                ],
              ),
      ),
    );
  }
}

/// One column per week, one row per weekday.
class HeatMap extends StatelessWidget {
  const HeatMap({super.key, required this.weeks});

  final List<List<DayActivity>> weeks;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    final weekday = DateFormat(
      'EEE',
      Localizations.localeOf(context).languageCode,
    );
    return Column(
      children: [
        for (var row = 0; row < 7; row++)
          Row(
            children: [
              SizedBox(
                width: 34,
                height: 16,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  // 5 January 1970 was a Monday.
                  child: MonoText(
                    weekday.format(DateTime.utc(1970, 1, 5 + row)),
                    size: 11,
                    color: p.inkSoft,
                  ),
                ),
              ),
              for (final week in weeks)
                Expanded(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(1.5),
                      child: _Cell(week[row]),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// Differs in fill and in shape, not in colour alone.
class _Cell extends StatelessWidget {
  const _Cell(this.activity);

  final DayActivity activity;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    if (activity == DayActivity.future) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: switch (activity) {
          DayActivity.leaf => DayleafPalette.pinkTint,
          DayActivity.marked => DayleafPalette.pink,
          _ => null,
        },
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: p.line.withValues(
            alpha: activity == DayActivity.none ? 0.3 : 1,
          ),
          width: activity == DayActivity.marked ? 2 : 1,
        ),
      ),
      child: const SizedBox.expand(),
    );
  }
}
