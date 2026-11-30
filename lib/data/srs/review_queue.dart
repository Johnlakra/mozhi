import '../models/flashcard.dart';
import 'fsrs.dart';

/// Kinds of practice a card can be shown as.
enum ExerciseType {
  /// Read the front, recall the meaning. Never needs audio.
  flashcard,

  /// Pick the meaning from options. Audio optional.
  multipleChoice,

  /// Hear it, type/pick it. Cannot work without audio.
  listening,

  /// Trace a script letter. No audio.
  tracing,
}

/// The single source of truth for "does this need audio right now?".
/// UI and quiz code must use this instead of guessing.
bool requiresAudio(Flashcard card, ExerciseType type) =>
    type == ExerciseType.listening || card.audioMode == AudioMode.needs;

class QueueItem {
  const QueueItem(this.card, this.exercise, {required this.isNew});
  final Flashcard card;
  final ExerciseType exercise;
  final bool isNew;
}

/// Builds today's session.
///
/// Voice independence lives here: when [audioEnabled] is false, any card whose
/// `audioMode == needs` is skipped and no `listening` exercise is generated —
/// the learner gets reading/recall variants instead. Core learning never waits
/// on audio, network or a microphone.
class ReviewQueueBuilder {
  const ReviewQueueBuilder();

  List<QueueItem> build({
    required List<Flashcard> cards,
    required Map<String, MemoryState> states,
    required DateTime now,
    required int newCardsPerDay,
    required bool audioEnabled,
    int maxReviews = 200,
    Set<String> excludeCategories = const {},
    String? onlyCategory,
    String? onlyTag,
  }) {
    bool eligible(Flashcard c) {
      if (excludeCategories.contains(c.category)) return false;
      if (onlyCategory != null && c.category != onlyCategory) return false;
      if (onlyTag != null && !c.tags.contains(onlyTag)) return false;
      if (!audioEnabled && c.audioMode == AudioMode.needs) return false;
      return true;
    }

    final due = <Flashcard>[];
    final fresh = <Flashcard>[];
    for (final c in cards.where(eligible)) {
      final s = states[c.key] ?? const MemoryState();
      if (s.isNew) {
        fresh.add(c);
      } else if (s.isDue(now)) {
        due.add(c);
      }
    }

    // most overdue first
    due.sort((a, b) {
      final da = states[a.key]!.due ?? now;
      final db = states[b.key]!.due ?? now;
      return da.compareTo(db);
    });
    // most useful first: frequency rank, then authoring order
    fresh.sort((a, b) {
      final f = a.freqRank.compareTo(b.freqRank);
      return f != 0 ? f : a.id.compareTo(b.id);
    });

    final items = <QueueItem>[
      for (final c in due.take(maxReviews)) QueueItem(c, _exerciseFor(c, audioEnabled, isNew: false), isNew: false),
      for (final c in fresh.take(newCardsPerDay)) QueueItem(c, _exerciseFor(c, audioEnabled, isNew: true), isNew: true),
    ];
    return items;
  }

  ExerciseType _exerciseFor(Flashcard c, bool audioEnabled, {required bool isNew}) {
    if (c.category == 'Vowel' || c.category == 'Consonant' || c.category == 'Chillu') {
      return isNew ? ExerciseType.tracing : ExerciseType.flashcard;
    }
    if (isNew) return ExerciseType.flashcard; // always meet a word by reading it first
    if (audioEnabled && c.audioMode != AudioMode.ignores && c.id.isEven) {
      return ExerciseType.listening;
    }
    return c.id % 3 == 0 ? ExerciseType.multipleChoice : ExerciseType.flashcard;
  }
}
