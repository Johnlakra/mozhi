import '../models/deck_progress.dart';
import '../models/flashcard.dart';
import '../models/review_log.dart';
import '../srs/fsrs.dart';
import 'learning_repository.dart';

/// Learning progress over a [LearningRepository]: FSRS memory state, the review
/// log, per-deck counters (XP, today's items, new cards introduced today) and
/// the global streak.
class ProgressStore {
  ProgressStore(this._repo, {Fsrs? fsrs}) : _fsrs = fsrs ?? Fsrs();

  final LearningRepository _repo;
  final Fsrs _fsrs;

  static const _kStreak = 'stats.streak';
  static const _kLastDay = 'stats.lastDay';

  LearningRepository get repository => _repo;

  Map<String, MemoryState> loadStates() => _repo.memoryStates();

  int get xp => _repo.allDeckProgress().fold(0, (sum, p) => sum + p.xp);
  int get streak => int.tryParse(_repo.setting(_kStreak) ?? '') ?? 0;
  int get spokenCount => _repo.allDeckProgress().fold(0, (sum, p) => sum + p.spokenCount);

  /// Items completed today across all decks (resets on a new day).
  int todayCount(DateTime now) => _repo.allDeckProgress().fold(0, (sum, p) => sum + p.todayCountOn(now));

  /// New cards already introduced today in [packId] — subtract from the daily goal.
  int newCardsSeenToday(String packId, DateTime now) => _repo.deckProgress(packId).todayNewOn(now);

  /// Applies one FSRS review: persists the new memory state, appends a
  /// [ReviewLog], bumps deck counters and the streak. Returns the new state.
  Future<MemoryState> review(Flashcard card, Rating rating, DateTime now, {MemoryState? current}) async {
    final before = current ?? _repo.memoryStates()[card.key] ?? const MemoryState();
    final after = _fsrs.review(before, rating, now);
    await _repo.saveMemoryState(card.key, after);
    await _repo.addReviewLog(
      ReviewLog.fromReview(
        cardKey: card.key,
        packId: card.packId,
        before: before,
        after: after,
        rating: rating,
        now: now,
      ),
    );
    await recordActivity(
      now,
      packId: card.packId,
      xpGained: rating == Rating.again ? 4 : 10,
      introducedNew: before.isNew,
      reviewed: true,
    );
    return after;
  }

  /// Record one completed item; maintains the streak by calendar day.
  Future<void> recordActivity(
    DateTime now, {
    required String packId,
    int xpGained = 10,
    bool introducedNew = false,
    bool reviewed = false,
    bool spoken = false,
  }) async {
    final today = DeckProgress.dayKey(now);
    final last = _repo.setting(_kLastDay);
    if (last != today) {
      final yesterday = DeckProgress.dayKey(now.subtract(const Duration(days: 1)));
      await _repo.putSettings({_kStreak: '${last == yesterday ? streak + 1 : 1}', _kLastDay: today});
    }
    final p = _repo.deckProgress(packId).rolledTo(now);
    await _repo.saveDeckProgress(
      p.copyWith(
        xp: p.xp + xpGained,
        todayCount: p.todayCount + 1,
        todayNew: p.todayNew + (introducedNew ? 1 : 0),
        totalReviews: p.totalReviews + (reviewed ? 1 : 0),
        spokenCount: p.spokenCount + (spoken ? 1 : 0),
      ),
    );
  }

  Future<void> recordSpoken(DateTime now, {required String packId}) =>
      recordActivity(now, packId: packId, xpGained: 8, spoken: true);
}
