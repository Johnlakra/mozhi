// Smoke test: the app boots into the 5-tab shell and every tab navigates —
// with voice OFF, no network and no microphone (CLAUDE.md "voice is optional").
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mozhi/app.dart';
import 'package:mozhi/common/widgets/mozhi_bottom_nav.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/services/audio/audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'s.onboarded': true, 's.engine': AudioEngine.off.name});
  final prefs = await SharedPreferences.getInstance();
  final silent = SilentAudio();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        // No platform audio plugins, no network: every backend is silent.
        audioServiceProvider.overrideWithValue(
          AudioResolver(cached: silent, device: silent, sarvam: silent, bhashini: silent, engine: AudioEngine.off),
        ),
      ],
      child: const MozhiApp(),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(() {
    // Tests run offline: never try to download fonts.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('boots into the 5-tab shell and every tab navigates (voice off, offline)', (tester) async {
    await _pumpApp(tester);

    final nav = find.byType(MozhiBottomNav);
    expect(nav, findsOneWidget);
    for (final label in ['Home', 'Learn', 'Speak', 'Grow', 'You']) {
      expect(find.descendant(of: nav, matching: find.text(label)), findsOneWidget);
    }

    final labels = ['Home', 'Learn', 'Speak', 'Grow', 'You'];
    for (var i = 0; i < labels.length; i++) {
      await tester.tap(find.descendant(of: nav, matching: find.text(labels[i])));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.widget<MozhiBottomNav>(nav).currentIndex, i);
    }
  });
}
