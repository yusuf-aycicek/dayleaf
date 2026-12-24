/// The user's history with the content. Immutable; every change returns a
/// new [ProgressState], which keeps the selection logic a pure function.
class ProgressState {
  const ProgressState({
    this.history = const [],
    this.cycles = const {},
    this.known = const {},
    this.reviews = const {},
    this.favorites = const {},
    this.lastApplied,
    this.droppedCount = 0,
    this.markDays = const {},
  });

  /// One entry per leaf (one or two a day), oldest first, at most [historyLimit] entries.
  final List<HistoryEntry> history;

  /// Per category: which pass through the items we are in and what was
  /// already shown in it. Nothing repeats until a category is exhausted.
  final Map<String, CategoryCycle> cycles;

  /// Words marked "I know this": never shown again.
  final Set<String> known;

  /// Words marked "show again", by item id.
  final Map<String, ReviewState> reviews;
  final Set<String> favorites;

  /// What was last set as the wallpaper, so the daily job can exit early.
  final AppliedWallpaper? lastApplied;

  /// Entries that no longer fit in [history].
  final int droppedCount;

  /// Days on which the user marked an item (recent ones only).
  final Set<int> markDays;

  /// Leaves shown so far.
  int get shownCount => droppedCount + history.length;

  static const int historyLimit = 730;

  HistoryEntry? entryFor(int day, [int slot = 0]) {
    for (var i = history.length - 1; i >= 0; i--) {
      if (history[i].isAt(day, slot)) return history[i];
      if (history[i].day < day) break;
    }
    return null;
  }

  /// The leaf right before the one of [day] and [slot], if it was shown
  /// yesterday or this morning.
  HistoryEntry? entryBefore(int day, int slot) =>
      slot == 1 ? entryFor(day) : entryFor(day - 1, 1) ?? entryFor(day - 1);

  ProgressState copyWith({
    List<HistoryEntry>? history,
    Map<String, CategoryCycle>? cycles,
    Set<String>? known,
    Map<String, ReviewState>? reviews,
    Set<String>? favorites,
    AppliedWallpaper? lastApplied,
    int? droppedCount,
    Set<int>? markDays,
  }) => ProgressState(
    history: history ?? this.history,
    cycles: cycles ?? this.cycles,
    known: known ?? this.known,
    reviews: reviews ?? this.reviews,
    favorites: favorites ?? this.favorites,
    lastApplied: lastApplied ?? this.lastApplied,
    droppedCount: droppedCount ?? this.droppedCount,
    markDays: markDays ?? this.markDays,
  );

  /// Records the style of a leaf in its history entry, if there is one.
  ProgressState withStyle(int day, String? styleName, {int slot = 0}) =>
      copyWith(
        history: [
          for (final h in history)
            h.isAt(day, slot) ? h.withStyle(styleName) : h,
        ],
      );

  /// "Try another style": [styleName] for that leaf only, kept even when
  /// the style settings would not choose it.
  ProgressState withTrialStyle(int day, String? styleName, {int slot = 0}) =>
      copyWith(
        history: [
          for (final h in history)
            h.isAt(day, slot) ? h.withStyle(styleName, trial: true) : h,
        ],
      );

  /// Adds [entry]; the oldest entry makes room when the history is full.
  ProgressState withEntry(HistoryEntry entry) {
    final next = [...history, entry]
      ..sort((a, b) => (a.day * 2 + a.slot).compareTo(b.day * 2 + b.slot));
    final extra = next.length - historyLimit;
    return copyWith(
      history: extra > 0 ? next.sublist(extra) : next,
      droppedCount: extra > 0 ? droppedCount + extra : droppedCount,
    );
  }

  ProgressState toggleFavorite(String itemId) {
    final next = {...favorites};
    if (!next.remove(itemId)) next.add(itemId);
    return copyWith(favorites: next);
  }

  Map<String, Object?> toJson() => {
    'history': [for (final h in history) h.toJson()],
    'cycles': {for (final e in cycles.entries) e.key: e.value.toJson()},
    'known': known.toList()..sort(),
    'reviews': {for (final e in reviews.entries) e.key: e.value.toJson()},
    'favorites': favorites.toList()..sort(),
    'lastApplied': lastApplied?.toJson(),
    'droppedCount': droppedCount,
    'markDays': markDays.toList()..sort(),
  };

  factory ProgressState.fromJson(Map<String, Object?> json) {
    Map<String, Object?> obj(Object? v) =>
        v is Map<String, Object?> ? v : const {};
    List<Object?> list(Object? v) => v is List<Object?> ? v : const [];
    return ProgressState(
      history: [
        for (final h in list(json['history']))
          if (h is Map<String, Object?>) HistoryEntry.fromJson(h),
      ],
      cycles: {
        for (final e in obj(json['cycles']).entries)
          if (e.value is Map<String, Object?>)
            e.key: CategoryCycle.fromJson(e.value as Map<String, Object?>),
      },
      known: {
        for (final id in list(json['known']))
          if (id is String) id,
      },
      reviews: {
        for (final e in obj(json['reviews']).entries)
          if (e.value is Map<String, Object?>)
            e.key: ReviewState.fromJson(e.value as Map<String, Object?>),
      },
      favorites: {
        for (final id in list(json['favorites']))
          if (id is String) id,
      },
      lastApplied: json['lastApplied'] is Map<String, Object?>
          ? AppliedWallpaper.fromJson(
              json['lastApplied'] as Map<String, Object?>,
            )
          : null,
      droppedCount: switch (json['droppedCount']) {
        final int n when n > 0 => n,
        _ => 0,
      },
      markDays: {
        for (final d in list(json['markDays']))
          if (d is int) d,
      },
    );
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.day,
    this.slot = 0,
    required this.itemId,
    required this.categoryId,
    this.isReview = false,
    this.styleName,
    this.trialStyle = false,
  });

  final int day;

  /// 0 for the morning (or the only) leaf of the day, 1 for the evening.
  final int slot;

  bool isAt(int day, int slot) => this.day == day && this.slot == slot;

  final String itemId;
  final String categoryId;

  /// The style recipe of that day, so the day keeps its look and
  /// "Surprise me" never repeats yesterday's.
  final String? styleName;

  /// True when [styleName] was picked with "Try another style": it holds
  /// for that day whatever the style settings say.
  final bool trialStyle;

  /// A trial style stays a trial while the name does not change.
  HistoryEntry withStyle(String? name, {bool trial = false}) => HistoryEntry(
    day: day,
    slot: slot,
    itemId: itemId,
    categoryId: categoryId,
    isReview: isReview,
    styleName: name,
    trialStyle: trial || (trialStyle && name == styleName),
  );

  /// True when the item came back because of "show again".
  final bool isReview;

  Map<String, Object?> toJson() => {
    'day': day,
    if (slot != 0) 'slot': slot,
    'itemId': itemId,
    'categoryId': categoryId,
    if (isReview) 'isReview': true,
    if (styleName != null) 'styleName': styleName,
    if (trialStyle) 'trialStyle': true,
  };

  factory HistoryEntry.fromJson(Map<String, Object?> json) => HistoryEntry(
    day: json['day'] as int,
    slot: json['slot'] == 1 ? 1 : 0,
    itemId: json['itemId'] as String,
    categoryId: json['categoryId'] as String,
    isReview: json['isReview'] as bool? ?? false,
    styleName: json['styleName'] as String?,
    trialStyle: json['trialStyle'] as bool? ?? false,
  );
}

class CategoryCycle {
  const CategoryCycle({this.cycle = 0, this.seen = const {}});

  final int cycle;
  final Set<String> seen;

  Map<String, Object?> toJson() => {
    'cycle': cycle,
    'seen': seen.toList()..sort(),
  };

  factory CategoryCycle.fromJson(Map<String, Object?> json) => CategoryCycle(
    cycle: json['cycle'] as int? ?? 0,
    seen: {
      for (final id in (json['seen'] as List<Object?>? ?? const []))
        if (id is String) id,
    },
  );
}

class ReviewState {
  const ReviewState({required this.stage, required this.dueDay});

  /// Index into [SpacedRepetition.intervals] of the interval that led to
  /// [dueDay].
  final int stage;
  final int dueDay;

  Map<String, Object?> toJson() => {'stage': stage, 'dueDay': dueDay};

  factory ReviewState.fromJson(Map<String, Object?> json) =>
      ReviewState(stage: json['stage'] as int, dueDay: json['dueDay'] as int);

  @override
  bool operator ==(Object other) =>
      other is ReviewState && other.stage == stage && other.dueDay == dueDay;

  @override
  int get hashCode => Object.hash(stage, dueDay);

  @override
  String toString() => 'ReviewState(stage: $stage, dueDay: $dueDay)';
}

/// Identifies one applied wallpaper. If today's key equals the last applied
/// key, the daily job has nothing to do.
class AppliedWallpaper {
  const AppliedWallpaper({required this.day, required this.key});

  final int day;

  /// Item, style, target and language: changing any of them means the
  /// wallpaper must be rendered again.
  final String key;

  Map<String, Object?> toJson() => {'day': day, 'key': key};

  factory AppliedWallpaper.fromJson(Map<String, Object?> json) =>
      AppliedWallpaper(day: json['day'] as int, key: json['key'] as String);
}
