// D · Speak shells, F · Languages, G · You — all usable with voice off, offline.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/common/widgets/mozhi_widgets.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/router/app_router.dart';
import 'package:mozhi/core/services/audio/audio_service.dart';
import 'package:mozhi/core/services/speech/speech_service.dart';
import 'package:mozhi/data/repositories/settings_store.dart';
import 'package:mozhi/features/packs/pack_detail_screen.dart';
import 'package:mozhi/features/profile/voice_settings_screen.dart';
import 'package:mozhi/features/speak/roleplay_screen.dart';

import '../helpers/fake_speech.dart';
import '../helpers/test_app.dart';

void main() {
  setUpOffline();

  group('Speak (open day one, voice optional)', () {
    testWidgets('voice off: no mic, self-rate works and counts', (tester) async {
      final container = await pumpMozhi(tester, location: '/speak');
      expect(find.text('Say this out loud'), findsOneWidget);
      expect(find.text('Voice is off — read it aloud from the script.'), findsOneWidget);
      expect(find.byType(MicButton), findsNothing);
      expect(find.byIcon(Icons.volume_up_rounded), findsNothing);

      await tapAndSettle(tester, find.text('I said it!'));
      expect(find.text('Said 1 of 5'), findsOneWidget);
      expect(container.read(learningProvider).today, 1);
    });

    testWidgets('voice on: listen + mic controls appear', (tester) async {
      await pumpMozhi(
        tester,
        location: '/speak',
        voice: true,
        speech: SpeechResolver(mic: const FixedMicAccess(MicPermission.granted), device: FakeRecognizer()),
      );
      expect(find.byType(ListenButton), findsNWidgets(2));
      expect(find.byType(MicButton), findsOneWidget);
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    });

    testWidgets('role-play: pick replies through to an encouraging finish', (tester) async {
      await pumpMozhi(tester, location: '/speak');
      await tester.scrollUntilVisible(find.text('At the tea shop'), 200);
      await tapAndSettle(tester, find.text('At the tea shop'));
      expect(find.byType(RoleplayScreen), findsOneWidget);

      await tapAndSettle(tester, find.text('One tea, please'));
      await tapAndSettle(tester, find.text('Yes, thanks'));
      await tapAndSettle(tester, find.text('How much?'));
      await tapAndSettle(tester, find.text('Okay, thank you!'));
      expect(find.text('Kollam! You ordered tea in Malayalam.'), findsOneWidget);
      await tapAndSettle(tester, find.text('Play again'));
      expect(find.text('One tea, please'), findsOneWidget);
    });
  });

  group('Languages', () {
    testWidgets('store → Malayalam detail (on device), Hindi (downloadable), Tamil (coming soon)', (tester) async {
      await pumpMozhi(tester, location: '/packs');
      expect(find.text('Languages'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('pack-ml-core')));
      expect(find.byType(PackDetailScreen), findsOneWidget);
      expect(find.text('Malayalam · Core'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Keep learning'), 200, scrollable: find.byType(Scrollable).last);
      expect(find.text('Keep learning'), findsOneWidget);
      expect(find.text('CC-BY-SA-4.0'), findsOneWidget);
      await tapAndSettle(tester, find.byTooltip('Back'));

      await tapAndSettle(tester, find.byKey(const Key('pack-hi-starter')));
      await tester.scrollUntilVisible(find.textContaining('Download ·'), 200, scrollable: find.byType(Scrollable).last);
      expect(find.textContaining('Download ·'), findsOneWidget);
      await tapAndSettle(tester, find.byTooltip('Back'));

      await tapAndSettle(tester, find.byKey(const Key('pack-ta-core')));
      expect(find.text('Coming soon'), findsWidgets);
    });

    testWidgets('import: bad JSON gets a friendly message; a valid pack is added and switchable', (tester) async {
      final container = await pumpMozhi(tester, location: '/packs/import');
      await tester.enterText(find.byKey(const Key('import-text')), '{not json');
      await tapAndSettle(tester, find.text('Import'));
      expect(find.textContaining("doesn't look like a Mozhi pack yet"), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('import-text')),
        '{"pack":{"id":"my-deck","name":"My deck","targetLang":"ml","script":"Malayalam","version":"1","cardCount":1},'
        '"cards":[{"id":1,"category":"Food","front":"ചായ","roman":"chāya","meanings":{"en":"tea"}}]}',
      );
      await tapAndSettle(tester, find.text('Import'));
      expect(find.textContaining('Added "My deck" with 1 cards'), findsOneWidget);

      container.read(routerProvider).go('/packs/my-deck');
      await settle(tester);
      await tester.scrollUntilVisible(find.text('Learn My deck'), 200, scrollable: find.byType(Scrollable).last);
      await tapAndSettle(tester, find.text('Learn My deck'));
      expect(container.read(settingsProvider).packId, 'my-deck');
    });
  });

  group('You', () {
    testWidgets('profile: goal picker and voice settings master toggle', (tester) async {
      final container = await pumpMozhi(tester, location: '/profile');
      expect(find.text('Asha'), findsOneWidget);
      await tapAndSettle(tester, find.text('Daily goal'));
      await tapAndSettle(tester, find.text('Casual'));
      expect(container.read(settingsProvider).goal, DailyGoal.casual);

      await tapAndSettle(tester, find.text('Voice & Audio'));
      expect(find.byType(VoiceSettingsScreen), findsOneWidget);
      expect(find.text('Pronunciation engine'), findsNothing); // voice off → picker hidden
      await tapAndSettle(tester, find.byType(Switch));
      expect(container.read(settingsProvider).engine, AudioEngine.auto);
      expect(find.text('PRONUNCIATION ENGINE'), findsOneWidget);
    });

    testWidgets('voice settings: engine picker swaps the chain live; OFF → silent', (tester) async {
      final container = await pumpMozhi(tester, location: '/voice', voice: true);
      expect(container.read(audioAvailableProvider), isTrue);
      expect(find.text('Ready'), findsWidgets); // fake on-device voice → Auto / Offline only ready
      expect(find.text('Unavailable'), findsWidgets); // no Sarvam / Bhashini keys in tests
      await tester.scrollUntilVisible(find.text('Test'), 200);
      expect(find.text('Test'), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const Key('engine-offlineOnly')), -200);

      await tapAndSettle(tester, find.byKey(const Key('engine-offlineOnly')));
      expect(container.read(settingsProvider).engine, AudioEngine.offlineOnly);
      expect(container.read(audioServiceProvider).engine, AudioEngine.offlineOnly);

      await tester.scrollUntilVisible(find.byType(Switch), -200);
      await tapAndSettle(tester, find.byType(Switch));
      expect(container.read(audioServiceProvider).engine, AudioEngine.off);
      expect(container.read(audioAvailableProvider), isFalse);
      expect(find.text('Test'), findsNothing);

      // Back on: the engine choice was remembered.
      await tapAndSettle(tester, find.byType(Switch));
      expect(container.read(settingsProvider).engine, AudioEngine.offlineOnly);
      expect(container.read(audioAvailableProvider), isTrue);
      await tester.scrollUntilVisible(find.byKey(const Key('clear-audio-cache')), 200);
      expect(find.byKey(const Key('clear-audio-cache')), findsOneWidget);
    });

    testWidgets('Sarvam picked without a key: falls back on-device, never blocks', (tester) async {
      final container = await pumpMozhi(tester, location: '/voice', voice: true, settings: {'s.engine': 'sarvam'});
      expect(container.read(audioServiceProvider).engine, AudioEngine.sarvam);
      expect(container.read(audioAvailableProvider), isTrue);
      await tapAndSettle(tester, find.byKey(const Key('engine-auto')));
      expect(container.read(settingsProvider).engine, AudioEngine.auto);
    });

    testWidgets('voice on but no engine usable: silent-mode note, no 🔊', (tester) async {
      final container = await pumpMozhi(tester, location: '/voice', voice: true, deviceVoice: false);
      expect(container.read(audioAvailableProvider), isFalse);
      await tester.scrollUntilVisible(find.textContaining('everything works in silent mode'), 200);
      expect(find.textContaining('everything works in silent mode'), findsOneWidget);
      expect(find.byType(ListenButton), findsNothing);
    });

    testWidgets('premium is informational and never blocks learning', (tester) async {
      await pumpMozhi(tester, location: '/premium');
      expect(find.text('Mozhi Plus'), findsOneWidget);
      await tapAndSettle(tester, find.text('Keep learning'));
      expect(find.text('Asha 👋'), findsOneWidget);
    });
  });
}
