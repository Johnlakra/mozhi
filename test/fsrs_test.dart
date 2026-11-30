import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/data/srs/fsrs.dart';

void main() {
  final fsrs = Fsrs();
  final t0 = DateTime(2026, 1, 1, 9);

  test('a new card rated Good is scheduled days out and enters review', () {
    final s = fsrs.review(const MemoryState(), Rating.good, t0);
    expect(s.phase, CardPhase.review);
    expect(s.stability, closeTo(Fsrs.defaultWeights[2], 1e-9));
    expect(s.due!.difference(t0).inDays, greaterThanOrEqualTo(1));
  });

  test('a new card rated Again comes back in minutes', () {
    final s = fsrs.review(const MemoryState(), Rating.again, t0);
    expect(s.phase, CardPhase.learning);
    expect(s.due!.difference(t0), Fsrs.relearnDelay);
  });

  test('intervals order again < hard < good < easy', () {
    var s = fsrs.review(const MemoryState(), Rating.good, t0);
    final when = s.due!;
    final p = fsrs.preview(s, when);
    expect(p[Rating.again]!, lessThan(p[Rating.hard]!));
    expect(p[Rating.hard]!, lessThan(p[Rating.good]!));
    expect(p[Rating.good]!, lessThanOrEqualTo(p[Rating.easy]!));
    s = fsrs.review(s, Rating.good, when);
    expect(s.reps, 2);
  });

  test('stability grows with repeated success', () {
    var s = fsrs.review(const MemoryState(), Rating.good, t0);
    var now = t0;
    final history = <double>[s.stability];
    for (var i = 0; i < 5; i++) {
      now = s.due!;
      s = fsrs.review(s, Rating.good, now);
      history.add(s.stability);
    }
    for (var i = 1; i < history.length; i++) {
      expect(history[i], greaterThan(history[i - 1]));
    }
  });

  test('a lapse reduces stability and counts a lapse', () {
    var s = fsrs.review(const MemoryState(), Rating.good, t0);
    s = fsrs.review(s, Rating.good, s.due!);
    final before = s.stability;
    s = fsrs.review(s, Rating.again, s.due!);
    expect(s.stability, lessThan(before));
    expect(s.lapses, 1);
    expect(s.phase, CardPhase.relearning);
  });

  test('difficulty stays within 1..10', () {
    var s = fsrs.review(const MemoryState(), Rating.again, t0);
    for (var i = 0; i < 30; i++) {
      s = fsrs.review(s, Rating.again, s.due!);
    }
    expect(s.difficulty, inInclusiveRange(1, 10));
  });

  test('retrievability is 90% at t == stability', () {
    expect(fsrs.retrievability(10, 10), closeTo(0.9, 1e-9));
  });

  test('state round-trips through JSON', () {
    final s = fsrs.review(const MemoryState(), Rating.good, t0);
    final back = MemoryState.fromJson(s.toJson());
    expect(back.stability, s.stability);
    expect(back.due, s.due);
    expect(back.phase, s.phase);
  });
}
