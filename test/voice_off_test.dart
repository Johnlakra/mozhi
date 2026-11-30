// /verify-voice-off: the core loop runs with the *production* engine set
// (cached clip, flutter_tts, Sarvam, Bhashini), voice OFF, no API keys, no
// network and no microphone — and never touches an audio/network plugin.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/features/learn/widgets/answer_option.dart';
import 'package:mozhi/common/widgets/mozhi_widgets.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/router/app_router.dart';
import 'package:mozhi/core/services/audio/audio_service.dart';
import 'package:mozhi/features/learn/learn_providers.dart';
import 'package:mozhi/features/grow/grow_screen.dart';
import 'package:mozhi/features/grow/stats_screen.dart';
import 'package:mozhi/features/learn/lesson_complete_screen.dart';
import 'package:mozhi/features/learn/quiz_builder.dart';
import 'package:mozhi/features/learn/quiz_screen.dart';
import 'package:mozhi/features/learn/review_screen.dart';
import 'package:mozhi/features/speak/speech_providers.dart';

import 'helpers/test_app.dart';

const _channels = [
  'flutter_tts',
  'com.ryanheise.just_audio.methods',
  'dev.fluttercommunity.plus/connectivity',
  'plugins.flutter.io/path_provider',
  'com.llfbandit.record/messages',
  'flutter.baseflow.com/permissions/methods',
  'plugin.csdcorp.com/speech_to_text',
];

/// Fails the test if any audio / network / mic plugin channel is touched.
List<String> watchPlugins(WidgetTester tester) {
  final calls = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  for (final name in _channels) {
    messenger.setMockMethodCallHandler(MethodChannel(name), (call) async {
      calls.add('$name.${call.method}');
      throw PlatformException(code: 'unavailable');
    });
  }
  addTearDown(() {
    for (final name in _channels) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
  });
  return calls;
}

void main() {
  setUpOffline();

  testWidgets(
    'voice OFF checklist walk: Home → topic → flashcards (flip + rate) → quiz answered → complete → progress',
    (tester) async {
      final calls = watchPlugins(tester);
      final container = await pumpMozhi(tester, realEngines: true, location: '/home');
      expect(container.read(audioAvailableProvider), isFalse);

      // Home → Learn tab → a topic.
      await tapAndSettle(tester, find.text('Learn').last);
      await tapAndSettle(tester, find.text('Greetings & basics'));
      expect(find.byType(ReviewScreen), findsOneWidget);
      expect(find.byIcon(Icons.volume_up_rounded), findsNothing, reason: 'no 🔊 with voice off');

      // Flashcards: flip, then alternate Got it / Again (buttons), any other item answered.
      var flips = 0;
      for (var guard = 0; guard < 40 && container.read(lessonResultProvider) == null; guard++) {
        if (find.byKey(const Key('flashcard')).evaluate().isNotEmpty) {
          await tapAndSettle(tester, find.byKey(const Key('flashcard')));
          await tapAndSettle(tester, find.text(flips.isEven ? 'Got it' : 'Again'));
          flips++;
        } else {
          await answerCurrentReviewItem(tester);
        }
      }
      expect(flips, greaterThan(0));
      await settle(tester);

      // Quick quiz: every question is a non-audio variant, answered correctly.
      expect(find.byType(QuizScreen), findsOneWidget);
      Finder option(String label) => find.widgetWithText(AnswerOption, label).first;
      for (var guard = 0; guard < 12 && find.byType(QuizScreen).evaluate().isNotEmpty; guard++) {
        final q = container.read(quizSessionProvider(null)).current;
        if (q == null) break;
        expect(q, isNot(isA<ListenQuestion>()), reason: 'no listening question with voice off');
        switch (q) {
          case MatchQuestion(:final cards):
            for (final c in cards) {
              await tapAndSettle(tester, option(c.front));
              await tapAndSettle(tester, option(c.meaning('en')));
            }
          case FillInQuestion(:final card):
            await tapAndSettle(tester, option(card.front));
          case McqQuestion(:final card):
            await tapAndSettle(tester, option(card.meaning('en')));
        }
        await tapAndSettle(tester, find.textContaining('Next').last);
      }

      // Lesson complete → progress.
      expect(find.byType(LessonCompleteScreen), findsOneWidget);
      final result = container.read(lessonResultProvider)!;
      expect(result.quizTotal, greaterThan(0));
      expect(result.quizCorrect, result.quizTotal);
      expect(container.read(learningProvider).today, greaterThan(0));
      expect(container.read(learningProvider).xp, greaterThan(0));
      await tapAndSettle(tester, find.text('Continue'));

      await tapAndSettle(tester, find.text('Grow').last);
      expect(find.byType(GrowScreen), findsOneWidget);
      final greet = container.read(milestonesProvider).firstWhere((m) => m.milestone.tag == 'milestone:greet');
      expect(greet.known, greaterThan(0), reason: 'progress shows the words just learned');
      container.read(routerProvider).go('/grow/stats');
      await settle(tester);
      expect(find.byType(StatsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      expect(calls, isEmpty, reason: 'no audio, network or mic plugin is touched while voice is off');
    },
  );

  testWidgets('voice OFF, real engines, no keys/network/mic: full core loop + Speak, zero plugin calls', (
    tester,
  ) async {
    final calls = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    for (final name in _channels) {
      messenger.setMockMethodCallHandler(MethodChannel(name), (call) async {
        calls.add('$name.${call.method}');
        throw PlatformException(code: 'unavailable');
      });
    }
    addTearDown(() {
      for (final name in _channels) {
        messenger.setMockMethodCallHandler(MethodChannel(name), null);
      }
    });

    final container = await pumpMozhi(tester, realEngines: true);
    final audio = container.read(audioServiceProvider);
    expect(audio.engine, AudioEngine.off, reason: 'master OFF resolves to silent');
    expect(container.read(audioAvailableProvider), isFalse);
    expect(await audio.speakText('നമസ്കാരം', langCode: 'ml-IN'), isFalse);

    // Home → flashcards (flip + rate) → quick quiz → lesson complete → Home.
    await tapAndSettle(tester, find.text('Continue →'));
    expect(find.byType(ReviewScreen), findsOneWidget);
    for (var guard = 0; guard < 30 && container.read(lessonResultProvider) == null; guard++) {
      await answerCurrentReviewItem(tester);
    }
    await settle(tester);
    expect(find.byType(QuizScreen), findsOneWidget);
    expect(find.text('LISTEN'), findsNothing);
    await tapAndSettle(tester, find.text('Skip'));
    expect(find.byType(LessonCompleteScreen), findsOneWidget);
    await tapAndSettle(tester, find.text('Continue'));
    expect(find.text("Today's goal done. Kollam!"), findsOneWidget);
    expect(container.read(learningProvider).today, 10);

    // Speak stays open with the real recognisers wired: no 🎤, self-rate counts.
    container.read(routerProvider).go('/speak');
    await settle(tester);
    expect(container.read(speechAvailableProvider), isFalse);
    expect(find.byType(MicButton), findsNothing);
    await tapAndSettle(tester, find.text('I said it!'));
    expect(container.read(learningProvider).today, 11);
    container.read(routerProvider).go('/speak/roleplay/tea');
    await settle(tester);
    expect(find.byType(MicButton), findsNothing);
    await tapAndSettle(tester, find.text('One tea, please'));
    expect(find.text('Yes, thanks'), findsOneWidget);

    expect(calls, isEmpty, reason: 'no audio, network or mic plugin is touched while voice is off');
  });
}
