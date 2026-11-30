import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/data/models/flashcard.dart';
import 'package:mozhi/data/srs/fsrs.dart';
import 'package:mozhi/data/srs/review_queue.dart';

Flashcard card(
  int id, {
  AudioMode mode = AudioMode.enhances,
  int freq = 100,
  String cat = 'Greeting',
  List<String> tags = const [],
}) => Flashcard(
  id: id,
  packId: 't',
  category: cat,
  front: 'x$id',
  roman: 'x',
  meanings: const {'en': 'x'},
  freqRank: freq,
  audioMode: mode,
  tags: tags,
);

void main() {
  const builder = ReviewQueueBuilder();
  final now = DateTime(2026, 1, 10);

  test('VOICE OFF: cards that need audio are never served', () {
    final cards = [card(1), card(2, mode: AudioMode.needs), card(3, mode: AudioMode.ignores)];
    final q = builder.build(cards: cards, states: const {}, now: now, newCardsPerDay: 10, audioEnabled: false);
    expect(q.map((i) => i.card.id), isNot(contains(2)));
    expect(q.any((i) => i.exercise == ExerciseType.listening), isFalse);
    expect(q.length, 2);
  });

  test('VOICE OFF: due reviews never become listening exercises', () {
    final cards = [for (var i = 1; i <= 20; i++) card(i)];
    final states = {
      for (final c in cards)
        c.key: MemoryState(
          phase: CardPhase.review,
          stability: 3,
          difficulty: 5,
          due: now.subtract(const Duration(days: 1)),
          lastReview: now.subtract(const Duration(days: 4)),
          reps: 2,
        ),
    };
    final q = builder.build(cards: cards, states: states, now: now, newCardsPerDay: 0, audioEnabled: false);
    expect(q, hasLength(20));
    expect(q.every((i) => !requiresAudio(i.card, i.exercise)), isTrue);
  });

  test('VOICE ON: audio-required cards are allowed', () {
    final cards = [card(1), card(2, mode: AudioMode.needs)];
    final q = builder.build(cards: cards, states: const {}, now: now, newCardsPerDay: 10, audioEnabled: true);
    expect(q.map((i) => i.card.id), contains(2));
  });

  test('new cards come in frequency order and respect the daily limit', () {
    final cards = [card(1, freq: 50), card(2, freq: 5), card(3, freq: 20), card(4, freq: 1)];
    final q = builder.build(cards: cards, states: const {}, now: now, newCardsPerDay: 3, audioEnabled: true);
    expect(q.map((i) => i.card.id).toList(), [4, 2, 3]);
    expect(q.every((i) => i.isNew), isTrue);
  });

  test('new words are always met by reading first', () {
    final q = builder.build(
      cards: [card(2), card(4)],
      states: const {},
      now: now,
      newCardsPerDay: 5,
      audioEnabled: true,
    );
    expect(q.every((i) => i.exercise == ExerciseType.flashcard), isTrue);
  });

  test('cards not yet due are left alone', () {
    final c = card(1);
    final states = {
      c.key: MemoryState(
        phase: CardPhase.review,
        stability: 10,
        difficulty: 5,
        due: now.add(const Duration(days: 3)),
        reps: 2,
      ),
    };
    final q = builder.build(cards: [c], states: states, now: now, newCardsPerDay: 5, audioEnabled: true);
    expect(q, isEmpty);
  });

  test('category and tag filters work; grammar can be excluded', () {
    final cards = [
      card(1, cat: 'Food', tags: ['milestone:food']),
      card(2, cat: 'Grammar'),
      card(3, cat: 'Greeting'),
    ];
    expect(
      builder
          .build(
            cards: cards,
            states: const {},
            now: now,
            newCardsPerDay: 9,
            audioEnabled: true,
            onlyTag: 'milestone:food',
          )
          .map((i) => i.card.id),
      [1],
    );
    expect(
      builder
          .build(
            cards: cards,
            states: const {},
            now: now,
            newCardsPerDay: 9,
            audioEnabled: true,
            excludeCategories: {'Grammar'},
          )
          .map((i) => i.card.id),
      isNot(contains(2)),
    );
  });
}
