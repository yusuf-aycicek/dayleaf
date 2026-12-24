import 'package:dayleaf/core/clock.dart';
import 'package:dayleaf/domain/progress.dart';
import 'package:dayleaf/domain/progress_stats.dart';
import 'package:dayleaf/domain/spaced_repetition.dart';
import 'package:flutter_test/flutter_test.dart';

ProgressState withDays(Iterable<int> days) => days.fold(
  const ProgressState(),
  (s, d) => s.withEntry(
    HistoryEntry(day: d, itemId: 'i$d', categoryId: 'motivation'),
  ),
);

void main() {
  // A Thursday.
  final today = dayIndexOf(DateTime(2026, 12, 24));

  test('the streak ends at a gap and survives a day that is still open', () {
    int streak(List<int> ago) => ProgressStats.of(
      withDays([for (final a in ago) today - a]),
      today,
    ).streak;
    expect(streak([]), 0);
    expect(streak([0]), 1);
    expect(streak([0, 1, 2, 4, 5]), 3);
    expect(streak([1, 2]), 2, reason: 'today has no leaf yet');
    expect(streak([2, 3]), 0);
  });

  test('weeks run Monday to Sunday and end with the current one', () {
    var s = withDays([today, today - 1, today - 3, today - 7 * 11 - 3]);
    s = SpacedRepetition.markKnown(s, 'x', today);
    final stats = ProgressStats.of(s, today);
    expect(stats.weeks, hasLength(12));
    expect(stats.weeks.last, [
      DayActivity.leaf,
      DayActivity.none,
      DayActivity.leaf,
      DayActivity.marked,
      DayActivity.future,
      DayActivity.future,
      DayActivity.future,
    ]);
    expect(stats.weeks.first.first, DayActivity.leaf);
    expect((stats.activeDays, stats.learned), (4, 1));
  });

  test('the total goes on when the history is full', () {
    const limit = ProgressState.historyLimit;
    final s = withDays([for (var d = 0; d < limit + 20; d++) d]);
    expect(s.history, hasLength(limit));
    expect(s.shownCount, limit + 20);
    expect(ProgressState.fromJson(s.toJson()).shownCount, limit + 20);
    // Saved by an older version: the history is all that is known.
    final old = s.toJson()..remove('droppedCount');
    expect(ProgressState.fromJson(old).shownCount, limit);
  });

  test('mark days are saved and old ones are dropped', () {
    var s = SpacedRepetition.markKnown(const ProgressState(), 'a', today - 200);
    s = SpacedRepetition.markRepeat(s, 'b', today - 5);
    s = SpacedRepetition.markKnown(s, 'c', today);
    expect(ProgressState.fromJson(s.toJson()).markDays, {today - 5, today});
  });
}
