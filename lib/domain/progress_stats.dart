import 'dart:math' as math;

import 'progress.dart';

/// A day in the 12-week heat map.
enum DayActivity {
  /// The day has not come yet.
  future,
  none,
  leaf,

  /// A leaf, and the user marked something ("I know this" / "show again").
  marked,
}

/// What the progress screen shows, worked out from the stored progress.
class ProgressStats {
  const ProgressStats({
    required this.streak,
    required this.shown,
    required this.learned,
    required this.weeks,
  });

  static const int weekCount = 12;

  /// Days in a row with a leaf, up to today. When today has none yet the
  /// streak still stands: it is counted up to yesterday.
  final int streak;

  /// Leaves shown so far.
  final int shown;

  /// Items marked "I know this".
  final int learned;

  /// The last [weekCount] weeks, oldest first, each Monday to Sunday.
  final List<List<DayActivity>> weeks;

  int get activeDays => weeks
      .expand((w) => w)
      .where((d) => d == DayActivity.leaf || d == DayActivity.marked)
      .length;

  factory ProgressStats.of(ProgressState state, int today) {
    final days = {for (final h in state.history) h.day};
    var streak = 0;
    for (
      var d = days.contains(today) ? today : today - 1;
      days.contains(d);
      d--
    ) {
      streak++;
    }
    // Day 0 (1 January 1970) was a Thursday.
    final monday = today - (today + 3) % 7;
    final first = monday - 7 * (weekCount - 1);
    return ProgressStats(
      streak: streak,
      shown: state.shownCount,
      learned: state.known.length,
      weeks: [
        for (var w = 0; w < weekCount; w++)
          [
            for (var d = first + 7 * w; d < first + 7 * (w + 1); d++)
              if (d > today)
                DayActivity.future
              else if (!days.contains(d))
                DayActivity.none
              else if (state.markDays.contains(d))
                DayActivity.marked
              else
                DayActivity.leaf,
          ],
      ],
    );
  }

  /// Marks older than the heat map are of no use; a little more is kept.
  static Set<int> withMark(Set<int> days, int today) => {
    for (final d in days)
      if (d > today - 7 * (weekCount + 2)) d,
    math.max(0, today),
  };
}
