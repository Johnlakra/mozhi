// Kili's state animations: poses per mood, reacting to progress, still under
// reduced motion, and decorative (hidden from screen readers) by default.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/common/widgets/kili_mascot.dart';

Widget host(Widget child, {bool reduced = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

void main() {
  group('KiliMood.forProgress', () {
    test('rests at 0, happy once started, celebrates when the goal is met', () {
      expect(KiliMood.forProgress(0), KiliMood.idle);
      expect(KiliMood.forProgress(0.3), KiliMood.happy);
      expect(KiliMood.forProgress(1), KiliMood.celebrate);
      expect(KiliMood.forProgress(1.4), KiliMood.celebrate);
    });
  });

  group('KiliPose', () {
    List<KiliPose> loop(KiliMood m) => [for (var i = 0; i <= 100; i++) KiliPose.at(m, i / 100)];

    test('idle: gentle bob and a blink once per loop', () {
      final poses = loop(KiliMood.idle);
      expect(poses.map((p) => p.dy).reduce((a, b) => a < b ? a : b), lessThan(0));
      expect(poses.where((p) => p.eyeOpen < 0.25), isNotEmpty, reason: 'blinks');
      expect(poses.where((p) => p.eyeOpen == 1).length, greaterThan(80), reason: 'eyes mostly open');
      expect(poses.every((p) => p.wing == 0), isTrue);
    });

    test('happy hops; celebrate hops higher and flaps', () {
      double peak(KiliMood m) => loop(m).map((p) => -p.dy).reduce((a, b) => a > b ? a : b);
      expect(peak(KiliMood.happy), greaterThan(0.04));
      expect(peak(KiliMood.celebrate), greaterThan(peak(KiliMood.happy)));
      expect(loop(KiliMood.celebrate).map((p) => p.wing).reduce((a, b) => a < b ? a : b), lessThan(-0.5));
      expect(loop(KiliMood.celebrate).map((p) => p.sparkle).toSet().length, greaterThan(10));
    });

    test('listening: head cocked, waves pulse, looks towards the sound', () {
      final poses = loop(KiliMood.listening);
      expect(poses.every((p) => p.tilt > 0), isTrue);
      expect(poses.every((p) => p.look > 0), isTrue);
      expect(poses.map((p) => p.waves).toSet().length, greaterThan(50));
    });

    test('still poses keep each mood readable without motion', () {
      expect(KiliPose.still(KiliMood.idle).eyeOpen, 1);
      expect(KiliPose.still(KiliMood.celebrate).wing, lessThan(0));
      expect(KiliPose.still(KiliMood.listening).waves, greaterThan(0));
    });
  });

  group('KiliMascot', () {
    testWidgets('animates with motion (frames keep coming)', (tester) async {
      await tester.pumpWidget(host(const KiliMascot(mood: KiliMood.happy)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('reduced motion: no animation is scheduled', (tester) async {
      await tester.pumpWidget(host(const KiliMascot(mood: KiliMood.celebrate), reduced: true));
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('animated: false holds still too', (tester) async {
      await tester.pumpWidget(host(const KiliMascot(animated: false)));
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('a mood change restarts the loop without errors', (tester) async {
      await tester.pumpWidget(host(const KiliMascot()));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpWidget(host(const KiliMascot(mood: KiliMood.celebrate)));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('decorative by default (excluded from semantics); labelled when asked', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(host(const KiliMascot(animated: false)));
      expect(find.bySemanticsLabel(RegExp('Kili')), findsNothing);
      await tester.pumpWidget(host(const KiliMascot(animated: false, semanticLabel: 'Kili waving')));
      expect(find.bySemanticsLabel('Kili waving'), findsOneWidget);
      semantics.dispose();
    });
  });
}
