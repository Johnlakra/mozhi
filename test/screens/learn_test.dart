// C · Learn — topic browser, flashcards (flip + swipe-to-rate), quick quiz,
// lesson complete, script tracing. All with voice OFF and no network unless
// a test says otherwise (and then every audio backend is still silent).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/router/app_router.dart';
import 'package:mozhi/data/models/language_pack.dart';
import 'package:mozhi/features/learn/learn_providers.dart';
import 'package:mozhi/features/learn/learn_screen.dart';
import 'package:mozhi/features/learn/lesson_complete_screen.dart';
import 'package:mozhi/features/learn/quiz_builder.dart';
import 'package:mozhi/features/learn/quiz_screen.dart';
import 'package:mozhi/features/learn/review_screen.dart';
import 'package:mozhi/features/learn/script_screen.dart';
import 'package:mozhi/features/learn/widgets/tracing_pad.dart';

import '../helpers/test_app.dart';

/// A tiny pack with `needs`-audio cards (one with a silent variant).
LanguagePack _audioPack() => LanguagePack.fromJson(
  jsonDecode('''
{"pack": {"id": "t", "name": "Test", "targetLang": "ml", "script": "Malayalam", "version": "1"},
 "cards": [
  {"id": 1, "freqRank": 1, "category": "Sound", "front": "ഴ", "roman": "zha", "meanings": {"en": "zha sound"},
   "audioMode": "needs", "silentVariant": "reading", "tags": []},
  {"id": 2, "freqRank": 2, "category": "Sound", "front": "റ", "roman": "ra", "meanings": {"en": "trilled ra"},
   "audioMode": "needs", "tags": []},
  {"id": 3, "freqRank": 3, "category": "Sound", "front": "ള", "roman": "la", "meanings": {"en": "retroflex la"},
   "audioMode": "enhances", "tags": []},
  {"id": 4, "freqRank": 4, "category": "Sound", "front": "ണ", "roman": "na", "meanings": {"en": "retroflex na"},
   "audioMode": "enhances", "tags": []}
 ]}
''') as Map<String, dynamic>,
);

void main() {
  setUpOffline();

  group('09 topic browser', () {
    testWidgets('lists every topic open, with grammar flagged OPTIONAL', (tester) async {
      await pumpMozhi(tester, location: '/learn');
      expect(find.byType(LearnScreen), findsOneWidget);
      expect(find.text('SURVIVAL FIRST'), findsOneWidget);
      expect(find.text('Greetings & basics'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Grammar patterns'), 300);
      expect(find.text('OPTIONAL'), findsOneWidget);
      // Grammar is tappable like any other topic — never a gate.
      await tapAndSettle(tester, find.text('Grammar patterns'));
      expect(find.byType(ReviewScreen), findsOneWidget);
      expect(find.byKey(const Key('flashcard')), findsOneWidget);
    });

    testWidgets('a topic opens its flashcards; Quiz pill opens a topic quiz', (tester) async {
      await pumpMozhi(tester, location: '/learn');
      await tapAndSettle(tester, find.text('Greetings & basics'));
      expect(find.byType(ReviewScreen), findsOneWidget);
      expect(find.text('1/9'), findsOneWidget);
      await tapAndSettle(tester, find.byTooltip('Close'));

      await tapAndSettle(tester, find.text('Quiz').first);
      expect(find.byType(QuizScreen), findsOneWidget);
    });
  });

  group('10/11 flashcard review', () {
    testWidgets('flip shows the back; Got it / Again advance; no audio controls with voice off', (tester) async {
      await pumpMozhi(tester, location: '/review?cat=Greeting');
      expect(find.text('1/9'), findsOneWidget);
      expect(find.text('Tap the card to see the meaning'), findsOneWidget);
      expect(find.text('Got it'), findsNothing);
      expect(find.byIcon(Icons.volume_up_rounded), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('flashcard')));
      expect(find.text('namaskāram'), findsOneWidget); // back: romanization
      await tapAndSettle(tester, find.text('Got it'));
      expect(find.text('2/9'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('flashcard')));
      await tapAndSettle(tester, find.text('Again'));
      expect(find.text('3/9'), findsOneWidget);
    });

    testWidgets('swipe right rates "Got it" once the card is flipped', (tester) async {
      final container = await pumpMozhi(tester, location: '/review?cat=Greeting');
      // Swiping the unflipped card does nothing (you see the answer first).
      await tester.drag(find.byKey(const Key('flashcard')), const Offset(300, 0));
      await settle(tester);
      expect(find.text('1/9'), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const Key('flashcard')));
      await tester.drag(find.byKey(const Key('flashcard')), const Offset(300, 0));
      await settle(tester);
      expect(find.text('2/9'), findsOneWidget);
      expect(container.read(learningProvider).today, 1);
    });

    testWidgets('voice on: listen buttons show on the card', (tester) async {
      await pumpMozhi(tester, location: '/review?cat=Greeting', voice: true);
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    });

    testWidgets('voice off: a needs-audio card is served as its reading version', (tester) async {
      await pumpMozhi(tester, location: '/review', pack: _audioPack());
      expect(find.text('Reading version'), findsOneWidget);
      expect(find.text('Listen — what does it mean?'), findsNothing);
      // Card 2 (needs, no silent variant) is skipped: 1 + 2 enhances cards.
      expect(find.text('1/3'), findsOneWidget);
    });

    testWidgets('voice on but no backend can play: listening degrades to reading', (tester) async {
      await pumpMozhi(tester, location: '/review', pack: _audioPack(), voice: true, voicePlays: false);
      expect(find.text('What does this mean?'), findsOneWidget);
      expect(find.text('ഴ'), findsOneWidget);
    });
  });

  group('12 quick quiz', () {
    test('builder never serves audio-only questions with audio off', () {
      final pack = loadMlCore();
      final cards = pack.inCategory('Greeting');
      final off = const QuizBuilder().build(lessonCards: cards, pool: pack.cards, audioAvailable: false);
      final on = const QuizBuilder().build(lessonCards: cards, pool: pack.cards, audioAvailable: true);
      expect(off, isNotEmpty);
      expect(off.whereType<ListenQuestion>(), isEmpty);
      expect(off.any((q) => q.needsAudio), isFalse);
      expect(off.first, isA<MatchQuestion>());
      expect(on.whereType<ListenQuestion>(), hasLength(1));
    });

    testWidgets('match question: pairing every word finishes it with encouragement', (tester) async {
      final container = await pumpMozhi(tester, location: '/quiz?cat=Greeting');
      expect(find.text('MATCH'), findsOneWidget);
      final q = container.read(quizSessionProvider('cat:Greeting')).current! as MatchQuestion;
      for (final c in q.cards) {
        await tapAndSettle(tester, find.text(c.front));
        await tapAndSettle(tester, find.text(c.meaning('en')));
      }
      await tapAndSettle(tester, find.text('Understood! Next'));
      expect(container.read(quizSessionProvider('cat:Greeting')).index, 1);
      expect(container.read(quizSessionProvider('cat:Greeting')).correct, 1);
    });

    testWidgets('skip goes straight to lesson complete (never a gate)', (tester) async {
      await pumpMozhi(tester, location: '/quiz?cat=Number');
      await tapAndSettle(tester, find.text('Skip'));
      expect(find.byType(LessonCompleteScreen), findsOneWidget);
    });
  });

  group('13 lesson complete', () {
    testWidgets('celebrates a real ability with XP, accuracy and streak', (tester) async {
      final container = await pumpMozhi(tester);
      final pack = loadMlCore();
      container
          .read(lessonResultProvider.notifier)
          .finishReview(
            LessonResult(cards: pack.inCategory('Greeting'), newWords: 9, correct: 8, answered: 9, xpGained: 84),
          );
      container.read(routerProvider).go('/complete');
      await settle(tester);

      expect(find.text('കൊള്ളാം! Kollam!'), findsOneWidget);
      expect(find.text('+84'), findsOneWidget);
      expect(find.text('89%'), findsOneWidget);
      expect(find.text('You met 9 new words.'), findsOneWidget);
      expect(find.textContaining('Greet & introduce yourself'), findsWidgets);

      await tapAndSettle(tester, find.text('Continue'));
      expect(find.text('Asha 👋'), findsOneWidget);
    });
  });

  group('14 script learn + tracing', () {
    testWidgets('letters open in any order and tracing counts as practice', (tester) async {
      final container = await pumpMozhi(tester, location: '/learn/script');
      expect(find.byType(ScriptScreen), findsOneWidget);
      expect(find.text('Vowels'), findsOneWidget);

      await tapAndSettle(tester, find.text('അ'));
      expect(find.byType(TraceScreen), findsOneWidget);
      final pad = find.byType(TracingPad);
      final gesture = await tester.startGesture(tester.getCenter(pad) - const Offset(100, 100));
      for (var i = 0; i < 30; i++) {
        await gesture.moveBy(const Offset(12, 8));
      }
      await gesture.up();
      await settle(tester);
      expect(find.text('Kollam! Your hand is learning the shape.'), findsOneWidget);
      expect(container.read(scriptPracticeProvider), 1);
      expect(container.read(learningProvider).today, 1);

      await tapAndSettle(tester, find.text('Next letter'));
      expect(find.text('Trace ā'), findsOneWidget);
    });
  });

  testWidgets('daily learn flow: Home → flashcards → quiz → lesson complete → Home (voice off)', (tester) async {
    final container = await pumpMozhi(tester);
    await tapAndSettle(tester, find.text('Continue →'));
    expect(find.byType(ReviewScreen), findsOneWidget);

    for (var guard = 0; guard < 30 && container.read(lessonResultProvider) == null; guard++) {
      await answerCurrentReviewItem(tester);
    }
    await settle(tester);
    expect(find.byType(QuizScreen), findsOneWidget);
    await tapAndSettle(tester, find.text('Skip'));
    expect(find.byType(LessonCompleteScreen), findsOneWidget);
    expect(container.read(learningProvider).today, 10);
    expect(container.read(learningProvider).streak, 1);

    await tapAndSettle(tester, find.text('Continue'));
    expect(find.text("Today's goal done. Kollam!"), findsOneWidget);
  });
}
