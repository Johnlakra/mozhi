import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/data/models/flashcard.dart';
import 'package:mozhi/data/repositories/settings_store.dart';
import 'package:mozhi/data/srs/fsrs.dart';
import 'package:mozhi/data/srs/review_queue.dart';

Flashcard card(
  int id, {
  AudioMode mode = AudioMode.enhances,
  int freq = 100,
  String cat = 'Greeting',
  List<String> tags = const [],
  ExerciseType? silent,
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
  silentVariant: silent,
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

  group('voice rule', () {
    final dueState = MemoryState(
      phase: CardPhase.review,
      stability: 3,
      difficulty: 5,
      due: now.subtract(const Duration(days: 1)),
      lastReview: now.subtract(const Duration(days: 4)),
      reps: 2,
    );

    test('audio OFF excludes needs-audio cards — new and due alike', () {
      final cards = [
        card(1, freq: 1, mode: AudioMode.needs),
        card(2, freq: 2),
        card(3, freq: 3, mode: AudioMode.needs),
        card(4, freq: 4, mode: AudioMode.ignores),
      ];
      final states = {cards[2].key: dueState};
      final q = builder.build(cards: cards, states: states, now: now, newCardsPerDay: 10, audioEnabled: false);
      expect(q.map((i) => i.card.id), [2, 4]);
      expect(q.any((i) => i.card.audioMode == AudioMode.needs), isFalse);
      expect(q.any((i) => i.needsAudio), isFalse);
    });

    test('a skipped needs-audio card does not eat the new-card budget', () {
      final cards = [card(1, freq: 1, mode: AudioMode.needs), card(2, freq: 2), card(3, freq: 3)];
      final q = builder.build(cards: cards, states: const {}, now: now, newCardsPerDay: 2, audioEnabled: false);
      expect(q.map((i) => i.card.id), [2, 3]);
    });

    test('audio OFF swaps a needs card for its declared reading/recall variant', () {
      final cards = [
        card(1, mode: AudioMode.needs, silent: ExerciseType.flashcard),
        card(2, mode: AudioMode.needs, silent: ExerciseType.multipleChoice),
        card(3, mode: AudioMode.needs),
      ];
      final states = {cards[1].key: dueState};
      final q = builder.build(cards: cards, states: states, now: now, newCardsPerDay: 10, audioEnabled: false);
      final byId = {for (final i in q) i.card.id: i};
      expect(byId.keys, unorderedEquals([1, 2]));
      expect(byId[1]!.exercise, ExerciseType.flashcard);
      expect(byId[2]!.exercise, ExerciseType.multipleChoice);
      expect(q.every((i) => i.isSilentVariant && !i.needsAudio), isTrue);
    });

    test('audio ON serves needs cards as listening, never as a silent variant', () {
      final c = card(1, mode: AudioMode.needs, silent: ExerciseType.flashcard);
      final q = builder.build(cards: [c], states: const {}, now: now, newCardsPerDay: 10, audioEnabled: true);
      expect(q.single.exercise, ExerciseType.listening);
      expect(q.single.isSilentVariant, isFalse);
      expect(q.single.needsAudio, isTrue);
    });

    test('audio OFF: enhances cards get reading/recall formats only', () {
      final cards = [for (var i = 1; i <= 12; i++) card(i)];
      final states = {for (final c in cards) c.key: dueState};
      final off = builder.build(cards: cards, states: states, now: now, newCardsPerDay: 0, audioEnabled: false);
      expect(off.map((i) => i.exercise).toSet(), {ExerciseType.flashcard, ExerciseType.multipleChoice});
      final on = builder.build(cards: cards, states: states, now: now, newCardsPerDay: 0, audioEnabled: true);
      expect(on.map((i) => i.exercise), contains(ExerciseType.listening));
    });

    test('requiresAudio covers both the exercise format and the card', () {
      final plain = card(1);
      final needs = card(2, mode: AudioMode.needs);
      final needsWithVariant = card(3, mode: AudioMode.needs, silent: ExerciseType.flashcard);
      expect(requiresAudio(plain, ExerciseType.listening), isTrue);
      expect(requiresAudio(plain, ExerciseType.flashcard), isFalse);
      expect(requiresAudio(needs, ExerciseType.flashcard), isTrue);
      expect(requiresAudio(needsWithVariant, ExerciseType.flashcard), isFalse);
      expect(requiresAudio(needsWithVariant, ExerciseType.multipleChoice), isTrue);
      expect(requiresAudio(needsWithVariant, ExerciseType.listening), isTrue);
    });

    test('silentVariant parses from pack JSON and refuses audio formats', () {
      Flashcard parse(String? v) =>
          Flashcard.fromJson({'id': 1, 'front': 'x', 'audioMode': 'needs', 'silentVariant': ?v}, packId: 't');
      expect(parse('reading').silentVariant, ExerciseType.flashcard);
      expect(parse('recall').silentVariant, ExerciseType.flashcard);
      expect(parse('mcq').silentVariant, ExerciseType.multipleChoice);
      expect(parse('listening').silentVariant, isNull);
      expect(parse(null).silentVariant, isNull);
    });
  });

  group('daily goal budget', () {
    final cards = [for (var i = 1; i <= 30; i++) card(i, freq: i)];

    test('new cards per day come from the goal', () {
      for (final goal in DailyGoal.values) {
        final q = builder.build(
          cards: cards,
          states: const {},
          now: now,
          newCardsPerDay: goal.newCardsPerDay,
          audioEnabled: false,
        );
        expect(q, hasLength(goal.newWords));
      }
    });

    test('new cards already met today are subtracted; never negative', () {
      final q = builder.build(
        cards: cards,
        states: const {},
        now: now,
        newCardsPerDay: 10,
        newCardsSeenToday: 7,
        audioEnabled: true,
      );
      expect(q.map((i) => i.card.id), [1, 2, 3]);
      final none = builder.build(
        cards: cards,
        states: const {},
        now: now,
        newCardsPerDay: 10,
        newCardsSeenToday: 25,
        audioEnabled: true,
      );
      expect(none, isEmpty);
    });

    test('due reviews come first, most overdue first, then new cards', () {
      final states = {
        cards[9].key: MemoryState(phase: CardPhase.review, stability: 2, due: now.subtract(const Duration(days: 1))),
        cards[19].key: MemoryState(phase: CardPhase.review, stability: 2, due: now.subtract(const Duration(days: 5))),
      };
      final q = builder.build(cards: cards, states: states, now: now, newCardsPerDay: 2, audioEnabled: false);
      expect(q.map((i) => i.card.id), [20, 10, 1, 2]);
      expect(q.map((i) => i.isNew), [false, false, true, true]);
    });
  });
}
