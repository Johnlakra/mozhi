import 'dart:math' as math;

import '../models/exercise.dart';
import '../models/flashcard.dart';
import 'fsrs.dart';

export '../models/exercise.dart';

/// The single source of truth for "does this need audio right now?".
/// UI and quiz code must use this instead of guessing.
///
/// - A `listening` exercise always needs audio.
/// - A card whose `audioMode == needs` needs audio — unless it is being shown
///   as its declared silent (reading/recall) variant.
bool requiresAudio(Flashcard card, ExerciseType type) {
  if (type.audioMode == AudioMode.needs) return true;
  if (card.audioMode == AudioMode.needs) return type != card.silentVariant;
  return false;
}

class QueueItem {
  const QueueItem(this.card, this.exercise, {required this.isNew, this.isSilentVariant = false});
  final Flashcard card;
  final ExerciseType exercise;
  final bool isNew;

  /// True when a `needs`-audio card was swapped for its reading/recall variant
  /// because voice is off or unavailable.
  final bool isSilentVariant;

  bool get needsAudio => requiresAudio(card, exercise);
}

/// Builds today's session: due reviews (most overdue first) followed by up to
/// the day's remaining new-card budget, new cards in `freqRank` order.
///
/// Voice independence lives here. When [build]'s `audioEnabled` is false
/// (voice switched off *or* no working audio backend):
/// - a card with `audioMode == needs` is served as its `silentVariant` if it
///   declares one, otherwise it is skipped entirely;
/// - no `listening` exercise is ever generated — `enhances` cards get reading
///   and recall formats instead.
/// Core learning never waits on audio, network or a microphone.
class ReviewQueueBuilder {
  const ReviewQueueBuilder();

  /// Script letters are met by tracing, then reviewed by reading.
  static const scriptCategories = {'Vowel', 'Consonant', 'Chillu'};

  List<QueueItem> build({
    required List<Flashcard> cards,
    required Map<String, MemoryState> states,
    required DateTime now,
    required int newCardsPerDay,
    required bool audioEnabled,
    int newCardsSeenToday = 0,
    int maxReviews = 200,
    Set<String> excludeCategories = const {},
    String? onlyCategory,
    String? onlyTag,
  }) {
    bool eligible(Flashcard c) {
      if (excludeCategories.contains(c.category)) return false;
      if (onlyCategory != null && c.category != onlyCategory) return false;
      if (onlyTag != null && !c.tags.contains(onlyTag)) return false;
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
      final byDue = da.compareTo(db);
      return byDue != 0 ? byDue : a.freqRank.compareTo(b.freqRank);
    });
    // most useful first: frequency rank, then authoring order
    fresh.sort((a, b) {
      final f = a.freqRank.compareTo(b.freqRank);
      return f != 0 ? f : a.id.compareTo(b.id);
    });

    final items = <QueueItem>[];
    for (final c in due) {
      if (items.length >= maxReviews) break;
      final item = _itemFor(c, audioEnabled, isNew: false);
      if (item != null) items.add(item);
    }
    final budget = math.max(0, newCardsPerDay - newCardsSeenToday);
    var added = 0;
    for (final c in fresh) {
      if (added >= budget) break;
      final item = _itemFor(c, audioEnabled, isNew: true);
      if (item == null) continue;
      items.add(item);
      added++;
    }
    assert(audioEnabled || items.every((i) => !i.needsAudio), 'voice rule: served an audio-only item with audio off');
    return items;
  }

  /// Null → the card cannot be served right now (audio-only, no silent variant).
  QueueItem? _itemFor(Flashcard c, bool audioEnabled, {required bool isNew}) {
    if (c.audioMode == AudioMode.needs) {
      if (audioEnabled) return QueueItem(c, ExerciseType.listening, isNew: isNew);
      final variant = c.silentVariant;
      return variant == null ? null : QueueItem(c, variant, isNew: isNew, isSilentVariant: true);
    }
    return QueueItem(c, _exerciseFor(c, audioEnabled, isNew: isNew), isNew: isNew);
  }

  ExerciseType _exerciseFor(Flashcard c, bool audioEnabled, {required bool isNew}) {
    if (scriptCategories.contains(c.category)) {
      return isNew ? ExerciseType.tracing : ExerciseType.flashcard;
    }
    if (isNew) return ExerciseType.flashcard; // always meet a word by reading it first
    if (audioEnabled && c.audioMode == AudioMode.enhances && c.id.isEven) {
      return ExerciseType.listening;
    }
    // reading / recall variants — identical with voice on or off
    return c.id % 3 == 0 ? ExerciseType.multipleChoice : ExerciseType.flashcard;
  }
}
