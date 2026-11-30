// Phase 7 polish: the in-app Reduce motion switch, haptics (and their
// switch), swipe-to-rate physics, keyboard rating, count-ups, confetti.
// All voice OFF and offline.
import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/app.dart';
import 'package:mozhi/common/widgets/mozhi_widgets.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/router/app_router.dart';
import 'package:mozhi/features/learn/learn_providers.dart';
import 'package:mozhi/features/learn/quiz_builder.dart';
import 'package:mozhi/features/learn/widgets/answer_option.dart';

import '../helpers/test_app.dart';

/// Records every `HapticFeedback.vibrate` sent to the platform.
List<String> recordHaptics(WidgetTester tester) {
  final calls = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'HapticFeedback.vibrate') calls.add('${call.arguments}');
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  return calls;
}

/// Turns the OS "reduce motion" flag off (pumpMozhi turns it on).
Future<void> motionOn(WidgetTester tester) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures();
  await tester.pump();
}

/// Unmounts and lets any running animation/timer finish.
Future<void> endMotion(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> scrollToKey(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(find.byKey(Key(key)), 200, scrollable: find.byType(Scrollable).first);
  await tester.pump();
}

bool reducedAt(WidgetTester tester, Finder f) => MediaQuery.of(tester.element(f)).disableAnimations;

Future<void> finishLesson(ProviderContainer container, WidgetTester tester) async {
  final pack = loadMlCore();
  container
      .read(lessonResultProvider.notifier)
      .finishReview(
        LessonResult(cards: pack.inCategory('Greeting'), newWords: 9, correct: 8, answered: 9, xpGained: 84),
      );
  container.read(routerProvider).go('/complete');
}

void main() {
  setUpOffline();

  group('Reduce motion setting', () {
    testWidgets('off by default: follows the OS flag', (tester) async {
      await pumpMozhi(tester, location: '/home');
      await motionOn(tester);
      expect(reducedAt(tester, find.byType(StreakBadge).first), isFalse);
      await endMotion(tester);
    });

    testWidgets('on: every screen sees disableAnimations even when the OS allows motion', (tester) async {
      final container = await pumpMozhi(tester, location: '/profile');
      await motionOn(tester);
      await scrollToKey(tester, 'reduce-motion');
      await tapAndSettle(tester, find.byKey(const Key('reduce-motion')));
      expect(container.read(settingsProvider).reduceMotion, isTrue);
      expect(container.read(learningRepositoryProvider).setting('s.motion'), 'reduced', reason: 'persisted');

      container.read(routerProvider).go('/review?cat=Greeting');
      await settle(tester);
      expect(reducedAt(tester, find.byKey(const Key('flashcard'))), isTrue);
      await endMotion(tester);
    });

    testWidgets('persisted value is applied on launch', (tester) async {
      await pumpMozhi(tester, location: '/home', settings: {'s.motion': 'reduced'});
      await motionOn(tester);
      expect(reducedAt(tester, find.byType(StreakBadge).first), isTrue);
      await endMotion(tester);
    });

    testWidgets('applyReduceMotion leaves the OS flag alone when the switch is off', (tester) async {
      late bool seen;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Builder(
            builder: (context) => applyReduceMotion(
              context,
              reduce: false,
              child: Builder(
                builder: (c) {
                  seen = MediaQuery.of(c).disableAnimations;
                  return const SizedBox();
                },
              ),
            ),
          ),
        ),
      );
      expect(seen, isTrue);
    });
  });

  group('haptics', () {
    testWidgets('lesson complete: success haptic; confetti only with motion', (tester) async {
      final calls = recordHaptics(tester);
      final container = await pumpMozhi(tester);
      await motionOn(tester);
      await finishLesson(container, tester);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final confetti = tester.widget<ConfettiWidget>(find.byType(ConfettiWidget));
      expect(confetti.confettiController.state, ConfettiControllerState.playing);
      expect(find.text('+84'), findsNothing, reason: 'XP is still counting up');
      await settle(tester, frames: 20);
      expect(calls, contains('HapticFeedbackType.successNotification'));
      expect(find.text('+84'), findsOneWidget, reason: 'count-up lands on the final value');
      await endMotion(tester);
    });

    testWidgets('lesson complete under reduced motion: haptic yes, confetti no, numbers at once', (tester) async {
      final calls = recordHaptics(tester);
      final container = await pumpMozhi(tester);
      await finishLesson(container, tester);
      await tester.pump();
      await tester.pump();
      expect(find.text('+84'), findsOneWidget);
      final confetti = tester.widget<ConfettiWidget>(find.byType(ConfettiWidget));
      expect(confetti.confettiController.state, ConfettiControllerState.stopped);
      await settle(tester);
      expect(calls, contains('HapticFeedbackType.successNotification'));
    });

    testWidgets('a reached milestone adds a medium tap', (tester) async {
      final calls = recordHaptics(tester);
      final container = await pumpMozhi(tester);
      final pack = loadMlCore();
      final greet = pack.withTag('milestone:greet');
      for (final c in greet) {
        for (var i = 0; i < 3; i++) {
          await container.read(learningProvider.notifier).answer(c, gotIt: true);
        }
      }
      expect(container.read(milestonesProvider).firstWhere((m) => m.milestone.tag == 'milestone:greet').done, isTrue);
      container.read(lessonResultProvider.notifier).finishReview(LessonResult(cards: greet, answered: greet.length));
      container.read(routerProvider).go('/complete');
      await settle(tester);
      expect(calls, containsAllInOrder(['HapticFeedbackType.successNotification', 'HapticFeedbackType.mediumImpact']));
    });

    testWidgets('flashcards: flip = selection click, Got it = light, Again = selection', (tester) async {
      final calls = recordHaptics(tester);
      await pumpMozhi(tester, location: '/review?cat=Greeting');
      await tapAndSettle(tester, find.byKey(const Key('flashcard')));
      expect(calls, ['HapticFeedbackType.selectionClick']);
      await tapAndSettle(tester, find.text('Got it'));
      expect(calls.last, 'HapticFeedbackType.lightImpact');
      await tapAndSettle(tester, find.byKey(const Key('flashcard')));
      calls.clear();
      await tapAndSettle(tester, find.text('Again'));
      expect(calls, ['HapticFeedbackType.selectionClick'], reason: 'a miss is never a harsh buzz');
    });

    testWidgets('quiz: correct pick = light tap, a miss = selection click', (tester) async {
      final calls = recordHaptics(tester);
      final container = await pumpMozhi(tester, location: '/quiz?cat=Greeting');
      Finder option(String label) => find.widgetWithText(AnswerOption, label).first;
      Future<void> answer({required bool right}) async {
        final q = container.read(quizSessionProvider('cat:Greeting')).current!;
        switch (q) {
          case MatchQuestion(:final cards):
            await tapAndSettle(tester, option(cards.first.front));
            final target = right ? cards.first : cards.last;
            await tapAndSettle(tester, option(target.meaning('en')));
          case FillInQuestion(:final options, :final card):
            await tapAndSettle(tester, option((right ? card : options.firstWhere((o) => o != card)).front));
          case McqQuestion(:final options, :final card):
            await tapAndSettle(tester, option((right ? card : options.firstWhere((o) => o != card)).meaning('en')));
        }
      }

      await answer(right: true);
      expect(calls, contains('HapticFeedbackType.lightImpact'));
      expect(calls, isNot(contains('HapticFeedbackType.heavyImpact')));

      // A fresh quiz, answered wrong: no "correct" tap.
      await tester.pumpWidget(const SizedBox());
      calls.clear();
      final again = await pumpMozhi(tester, location: '/quiz?cat=Greeting');
      final q = again.read(quizSessionProvider('cat:Greeting')).current!;
      switch (q) {
        case MatchQuestion(:final cards):
          await tapAndSettle(tester, option(cards.first.front));
          await tapAndSettle(tester, option(cards.last.meaning('en')));
        case FillInQuestion(:final options, :final card):
          await tapAndSettle(tester, option(options.firstWhere((o) => o != card).front));
        case McqQuestion(:final options, :final card):
          await tapAndSettle(tester, option(options.firstWhere((o) => o != card).meaning('en')));
      }
      expect(calls, isNot(contains('HapticFeedbackType.lightImpact')), reason: 'no "correct" tap on a miss');
    });

    testWidgets('Haptics switch off: no vibration anywhere', (tester) async {
      final calls = recordHaptics(tester);
      final container = await pumpMozhi(tester, location: '/review?cat=Greeting', settings: {'s.haptics': 'false'});
      await tapAndSettle(tester, find.byKey(const Key('flashcard')));
      await tapAndSettle(tester, find.text('Got it'));
      await finishLesson(container, tester);
      await settle(tester);
      expect(calls, isEmpty);
    });

    testWidgets('Haptics switch is on the profile and persists', (tester) async {
      final container = await pumpMozhi(tester, location: '/profile');
      await scrollToKey(tester, 'haptics');
      await tapAndSettle(tester, find.byKey(const Key('haptics')));
      expect(container.read(settingsProvider).haptics, isFalse);
      expect(container.read(learningRepositoryProvider).setting('s.haptics'), 'false');
    });
  });

  group('swipe-to-rate physics (motion on)', () {
    testWidgets('a short drag springs back without rating', (tester) async {
      final container = await pumpMozhi(tester, location: '/review?cat=Greeting');
      await motionOn(tester);
      await tapAndSettle(tester, find.byKey(const Key('flashcard')));
      final start = tester.getCenter(find.byKey(const Key('flashcard')));
      final g = await tester.startGesture(start);
      for (var i = 0; i < 6; i++) {
        await g.moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(milliseconds: 300)); // slow → no fling
      await g.up();
      await settle(tester);
      expect(find.text('1/9'), findsOneWidget);
      expect(container.read(learningProvider).today, 0);
      final t = tester.widget<Transform>(
        find.descendant(of: find.byKey(const Key('flashcard')), matching: find.byType(Transform)).first,
      );
      expect(t.transform.getTranslation().x, closeTo(0, 1), reason: 'sprang back to the centre');
      await endMotion(tester);
    });

    testWidgets('a long drag flies the card off, then rates it "Got it"', (tester) async {
      final container = await pumpMozhi(tester, location: '/review?cat=Greeting');
      await motionOn(tester);
      await tapAndSettle(tester, find.byKey(const Key('flashcard')));
      await tester.drag(find.byKey(const Key('flashcard')), const Offset(300, 0));
      await tester.pump(const Duration(milliseconds: 60));
      expect(container.read(learningProvider).today, 0, reason: 'still flying');
      await settle(tester);
      expect(find.text('2/9'), findsOneWidget);
      expect(container.read(learningProvider).today, 1);
      await endMotion(tester);
    });

    testWidgets('left swipe = Again', (tester) async {
      await pumpMozhi(tester, location: '/review?cat=Greeting');
      await tapAndSettle(tester, find.byKey(const Key('flashcard')));
      await tester.drag(find.byKey(const Key('flashcard')), const Offset(-300, 0));
      await settle(tester);
      expect(find.text('2/9'), findsOneWidget);
    });
  });

  group('keyboard / switch access on flashcards', () {
    testWidgets('Space flips; → rates Got it; ← rates Again', (tester) async {
      final container = await pumpMozhi(tester, location: '/review?cat=Greeting');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await settle(tester);
      expect(find.text('Got it'), findsOneWidget, reason: 'flipped');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settle(tester);
      expect(find.text('2/9'), findsOneWidget);
      expect(container.read(learningProvider).today, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft); // not flipped yet → ignored
      await settle(tester);
      expect(find.text('2/9'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await settle(tester);
      expect(find.text('3/9'), findsOneWidget);
    });
  });

  group('CountUp', () {
    Widget host(Widget child, {bool reduced = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduced),
      child: Directionality(textDirection: TextDirection.ltr, child: child),
    );

    testWidgets('counts from → to with motion', (tester) async {
      await tester.pumpWidget(host(CountUp(value: 100, format: (n) => '+$n')));
      await tester.pump(const Duration(milliseconds: 200));
      final mid = tester.widget<Text>(find.byType(Text)).data!;
      expect(mid, isNot('+100'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('+100'), findsOneWidget);
    });

    testWidgets('final value at once when motion is reduced', (tester) async {
      await tester.pumpWidget(host(const CountUp(value: 42), reduced: true));
      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('StatTile count keeps the formatted value and a stable semantics label', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const Material(
            child: StatTile(value: '89%', count: 89, label: 'understood'),
          ),
        ),
      );
      expect(find.bySemanticsLabel('understood: 89%'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('89%'), findsOneWidget);
      semantics.dispose();
    });
  });
}
