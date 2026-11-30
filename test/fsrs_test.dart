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

  group('simulated days', () {
    // One card, reviewed on its due date each time (a diligent learner).
    List<({MemoryState state, int interval})> run(List<Rating> ratings) {
      var s = const MemoryState();
      var now = t0;
      final out = <({MemoryState state, int interval})>[];
      for (final r in ratings) {
        s = fsrs.review(s, r, now);
        out.add((state: s, interval: s.due!.difference(now).inDays));
        now = s.due!;
      }
      return out;
    }

    test('intervals grow on Good: day-scale and strictly increasing', () {
      final steps = run(List.filled(6, Rating.good));
      final days = [for (final s in steps) s.interval];
      for (var i = 1; i < days.length; i++) {
        expect(days[i], greaterThan(days[i - 1]), reason: 'intervals $days');
      }
      expect(days.first, inInclusiveRange(1, 7));
      expect(days.last, greaterThan(30), reason: 'six good reviews should reach months: $days');
      expect(days.last, lessThanOrEqualTo(fsrs.maximumIntervalDays));
    });

    test('Easy grows faster than Good, Hard slower', () {
      int last(Rating r) => run([Rating.good, ...List.filled(4, r)]).last.interval;
      expect(last(Rating.easy), greaterThan(last(Rating.good)));
      expect(last(Rating.hard), lessThan(last(Rating.good)));
      expect(last(Rating.hard), greaterThanOrEqualTo(1));
    });

    test('Again shrinks: back in minutes, then a shorter day-scale interval', () {
      final steps = run([Rating.good, Rating.good, Rating.good, Rating.again, Rating.good]);
      final beforeLapse = steps[2];
      final lapse = steps[3];
      final recovered = steps[4];
      expect(lapse.state.due!.difference(lapse.state.lastReview!), Fsrs.relearnDelay);
      expect(lapse.state.stability, lessThan(beforeLapse.state.stability));
      expect(recovered.interval, lessThan(beforeLapse.interval));
      expect(recovered.interval, greaterThanOrEqualTo(1));
      expect(recovered.state.phase, CardPhase.review);
      expect(recovered.state.lapses, 1);
    });

    test('2-button UI maps Got it → good and Again → again', () {
      expect(Rating.fromGotIt(true), Rating.good);
      expect(Rating.fromGotIt(false), Rating.again);
      final s = fsrs.answer(const MemoryState(), gotIt: true, now: t0);
      expect(s.stability, fsrs.review(const MemoryState(), Rating.good, t0).stability);
    });

    test('retrievability decays over time and is ~0.9 when due', () {
      final s = fsrs.review(const MemoryState(), Rating.good, t0);
      expect(fsrs.retrievabilityAt(const MemoryState(), t0), 0);
      expect(fsrs.retrievabilityAt(s, t0), closeTo(1, 1e-9));
      final atDue = fsrs.retrievabilityAt(s, s.due!);
      expect(atDue, closeTo(fsrs.desiredRetention, 0.05));
      expect(fsrs.retrievabilityAt(s, s.due!.add(const Duration(days: 30))), lessThan(atDue));
    });

    test('a mixed 60-day history keeps every invariant', () {
      final pattern = [Rating.good, Rating.again, Rating.good, Rating.hard, Rating.easy, Rating.good, Rating.again];
      var s = const MemoryState();
      var now = t0;
      for (var i = 0; now.difference(t0).inDays < 60; i++) {
        final next = fsrs.review(s, pattern[i % pattern.length], now);
        expect(next.due!.isAfter(now), isTrue);
        expect(next.difficulty, inInclusiveRange(1, 10));
        expect(next.stability, greaterThan(0));
        expect(next.reps, s.reps + 1);
        s = next;
        now = s.due!;
      }
      expect(s.lapses, greaterThan(0));
    });
  });
}
