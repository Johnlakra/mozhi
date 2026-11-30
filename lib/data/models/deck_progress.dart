import 'package:flutter/foundation.dart';

/// Per-pack daily counters and totals. The streak itself is global (see
/// `ProgressStore`), because it measures the learner, not a deck.
@immutable
class DeckProgress {
  const DeckProgress({
    required this.packId,
    this.xp = 0,
    this.day,
    this.todayCount = 0,
    this.todayNew = 0,
    this.totalReviews = 0,
    this.spokenCount = 0,
  });

  final String packId;
  final int xp;

  /// Calendar day (`yyyy-m-d`, local time) the daily counters belong to.
  final String? day;

  /// Items completed on [day].
  final int todayCount;

  /// New cards introduced on [day] — caps the daily new-card budget.
  final int todayNew;
  final int totalReviews;
  final int spokenCount;

  static String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  int todayCountOn(DateTime now) => day == dayKey(now) ? todayCount : 0;
  int todayNewOn(DateTime now) => day == dayKey(now) ? todayNew : 0;

  /// Rolls the daily counters over if [now] is a new day.
  DeckProgress rolledTo(DateTime now) {
    final today = dayKey(now);
    if (day == today) return this;
    return DeckProgress(packId: packId, xp: xp, day: today, totalReviews: totalReviews, spokenCount: spokenCount);
  }

  DeckProgress copyWith({int? xp, String? day, int? todayCount, int? todayNew, int? totalReviews, int? spokenCount}) =>
      DeckProgress(
        packId: packId,
        xp: xp ?? this.xp,
        day: day ?? this.day,
        todayCount: todayCount ?? this.todayCount,
        todayNew: todayNew ?? this.todayNew,
        totalReviews: totalReviews ?? this.totalReviews,
        spokenCount: spokenCount ?? this.spokenCount,
      );
}
