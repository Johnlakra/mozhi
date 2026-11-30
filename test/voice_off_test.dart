// /verify-voice-off: the core loop runs with the *production* engine set
// (cached clip, flutter_tts, Sarvam, Bhashini), voice OFF, no API keys, no
// network and no microphone — and never touches an audio/network plugin.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/common/widgets/mozhi_widgets.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/router/app_router.dart';
import 'package:mozhi/core/services/audio/audio_service.dart';
import 'package:mozhi/features/learn/learn_providers.dart';
import 'package:mozhi/features/learn/lesson_complete_screen.dart';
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

void main() {
  setUpOffline();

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
