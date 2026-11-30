// 15 · Speak practice + 16 · role-play with the speech layer: self-rate when
// there's no mic, gentle fallback on denial, a score with a (fake) recogniser.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/common/widgets/mozhi_widgets.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/services/speech/speech_service.dart';
import 'package:mozhi/features/speak/speak_providers.dart';
import 'package:mozhi/features/speak/speech_providers.dart';

import '../helpers/fake_speech.dart';
import '../helpers/test_app.dart';

void main() {
  setUpOffline();

  SpeechResolver speechWith({MicAccess mic = const FixedMicAccess(MicPermission.granted), FakeRecognizer? r}) =>
      SpeechResolver(mic: mic, device: r ?? FakeRecognizer());

  group('Speak practice', () {
    testWidgets('no mic (voice on, no recogniser): no 🎤, self-rate counts toward progress', (tester) async {
      final container = await pumpMozhi(tester, location: '/speak', voice: true);
      expect(container.read(audioAvailableProvider), isTrue); // 🔊 still offered
      expect(container.read(speechAvailableProvider), isFalse);
      expect(find.byType(MicButton), findsNothing);
      expect(find.byType(ListenButton), findsNWidgets(2));

      final xp = container.read(learningProvider).xp;
      await tapAndSettle(tester, find.text('I said it!'));
      expect(find.text('Said 1 of 5'), findsOneWidget);
      expect(container.read(learningProvider).today, 1);
      expect(container.read(learningProvider).xp, greaterThan(xp));
    });

    testWidgets('permission denied: friendly inline note, no dialog, self-rate still counts', (tester) async {
      final mic = CountingMic(MicPermission.denied);
      final recognizer = FakeRecognizer(say: () => 'never');
      final container = await pumpMozhi(
        tester,
        location: '/speak',
        voice: true,
        speech: speechWith(mic: mic, r: recognizer),
      );
      expect(mic.requests, 0); // nothing asked until the learner taps 🎤
      await tapAndSettle(tester, find.byType(MicButton));

      expect(mic.requests, 1);
      expect(recognizer.calls.where((c) => c.startsWith('start')), isEmpty);
      expect(find.byKey(const Key('speech-fallback')), findsOneWidget);
      expect(find.textContaining("Kili won't use the mic"), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);

      await tapAndSettle(tester, find.text('I said it!'));
      expect(find.text('Said 1 of 5'), findsOneWidget);
      expect(container.read(learningProvider).today, 1);
    });

    testWidgets('mic + fake recogniser: record → score card, counts once, Next moves on', (tester) async {
      final recognizer = FakeRecognizer();
      final container = await pumpMozhi(
        tester,
        location: '/speak',
        voice: true,
        speech: speechWith(r: recognizer),
      );
      recognizer.say = () => container.read(currentPhraseProvider)!.front;

      await tapAndSettle(tester, find.byType(MicButton)); // start
      expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
      expect(find.text("Listening… tap ■ when you're done"), findsOneWidget);
      await tapAndSettle(tester, find.byType(MicButton)); // stop → score

      expect(find.byKey(const Key('speech-score')), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Kollam! Spot on.'), findsOneWidget);
      expect(find.text('Said 1 of 5'), findsOneWidget);
      expect(container.read(learningProvider).today, 1);

      final first = container.read(currentPhraseProvider)!.front;
      await tapAndSettle(tester, find.text('Next'));
      expect(container.read(currentPhraseProvider)!.front, isNot(first));
      expect(find.text('Said 1 of 5'), findsOneWidget); // not counted twice
      expect(find.byKey(const Key('speech-score')), findsNothing);
    });

    testWidgets('a near miss is still encouraging and flags what to polish', (tester) async {
      final recognizer = FakeRecognizer();
      final container = await pumpMozhi(
        tester,
        location: '/speak',
        voice: true,
        speech: speechWith(r: recognizer),
      );
      final target = container.read(currentPhraseProvider)!.front;
      recognizer.say = () => target.substring(0, target.length - 1);

      await tapAndSettle(tester, find.byType(MicButton));
      await tapAndSettle(tester, find.byType(MicButton));
      expect(find.byKey(const Key('speech-score')), findsOneWidget);
      expect(find.textContaining(RegExp('wrong|incorrect', caseSensitive: false)), findsNothing);
      expect(container.read(learningProvider).today, 1);
    });

    testWidgets('nothing heard → gentle retry note, nothing counted yet', (tester) async {
      final container = await pumpMozhi(
        tester,
        location: '/speak',
        voice: true,
        speech: speechWith(r: FakeRecognizer(say: () => '')),
      );
      await tapAndSettle(tester, find.byType(MicButton));
      await tapAndSettle(tester, find.byType(MicButton));
      expect(find.textContaining("Kili didn't catch that"), findsOneWidget);
      expect(container.read(learningProvider).today, 0);
      expect(find.text('I said it!'), findsOneWidget);
    });
  });

  group('Role-play: pick OR speak', () {
    testWidgets('saying a reply moves the chat on with an encouraging score', (tester) async {
      final recognizer = FakeRecognizer(say: () => 'ഒരു ചായ വേണം');
      await pumpMozhi(
        tester,
        location: '/speak/roleplay/tea',
        voice: true,
        speech: speechWith(r: recognizer),
      );
      expect(find.text('Your reply — tap 🎤 and say it, or tap one'), findsOneWidget);

      await tapAndSettle(tester, find.byType(MicButton));
      await tapAndSettle(tester, find.byType(MicButton));
      expect(find.byKey(const Key('roleplay-said-score')), findsOneWidget);
      expect(find.textContaining('You said it · 100%'), findsOneWidget);
      expect(find.text('Yes, thanks'), findsOneWidget); // next turn's replies

      // Tapping still works alongside speaking.
      await tapAndSettle(tester, find.text('Yes, thanks'));
      expect(find.text('How much?'), findsOneWidget);
    });

    testWidgets('an unclear reply keeps the options and asks gently', (tester) async {
      await pumpMozhi(
        tester,
        location: '/speak/roleplay/tea',
        voice: true,
        speech: speechWith(r: FakeRecognizer(say: () => 'hello')),
      );
      await tapAndSettle(tester, find.byType(MicButton));
      await tapAndSettle(tester, find.byType(MicButton));
      expect(find.textContaining('Good try! Kili heard "hello"'), findsOneWidget);
      expect(find.text('One tea, please'), findsOneWidget);
      await tapAndSettle(tester, find.text('One tea, please'));
      expect(find.text('Yes, thanks'), findsOneWidget);
    });

    testWidgets('voice off: no mic, picking replies works', (tester) async {
      await pumpMozhi(tester, location: '/speak/roleplay/auto');
      expect(find.byType(MicButton), findsNothing);
      expect(find.text('Your reply — say it out loud, then tap'), findsOneWidget);
      await tapAndSettle(tester, find.text('Bus stand'));
      expect(find.text('Please put the meter on'), findsOneWidget);
    });
  });
}
