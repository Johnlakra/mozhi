// Shared harness for screen tests: the real app (router, providers, theme)
// on an in-memory store, with every audio backend silent and no network.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/app.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/router/app_router.dart';
import 'package:mozhi/core/services/audio/audio_service.dart';
import 'package:mozhi/core/services/speech/speech_service.dart';
import 'package:mozhi/data/models/language_pack.dart';
import 'package:mozhi/data/repositories/learning_repository.dart';
import 'package:mozhi/data/repositories/memory_learning_repository.dart';
import 'package:mozhi/data/repositories/pack_files.dart';
import 'package:mozhi/data/repositories/pack_repository.dart';
import 'package:mozhi/features/learn/widgets/answer_option.dart';
import 'package:mozhi/features/speak/speech_providers.dart';

/// Reads assets straight from disk, synchronously, so large packs load inside
/// the fake-async test zone (rootBundle would hop to an isolate and hang).
class FileAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => SynchronousFuture(ByteData.sublistView(File(key).readAsBytesSync()));

  @override
  Future<String> loadString(String key, {bool cache = true}) => SynchronousFuture(File(key).readAsStringSync());
}

LanguagePack loadMlCore() =>
    LanguagePack.fromJson(jsonDecode(File('assets/packs/ml-core.json').readAsStringSync()) as Map<String, dynamic>);

void setUpOffline() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
}

/// A plugin-free, network-free stand-in for an on-device voice.
class FakeDeviceVoice implements AudioService {
  FakeDeviceVoice({this.plays = true});
  final bool plays;
  final List<String> spoken = [];
  @override
  String get name => 'device-tts';
  @override
  Future<bool> isAvailable(String locale) async => true;
  @override
  Future<bool> canSpeak(SpeechRequest request) async => true;
  @override
  Future<bool> speak(SpeechRequest request) async {
    spoken.add(request.text);
    return plays;
  }

  @override
  Future<void> prime(SpeechRequest request) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

/// The bundled index + sample packs, served from disk; downloads cached in memory.
PackRepository testPackRepository(LearningRepository? store, {PackFiles? files}) =>
    PackRepository(bundle: FileAssetBundle(), store: store, files: files ?? MemoryPackFiles(), indexUrl: '');

/// Pumps the whole app. Voice is OFF by default. Backends never touch a
/// plugin or the network: with [voice] on, a fake on-device voice is
/// "installed" (set [voicePlays] false to make every playback fail, or
/// [deviceVoice] false for no usable engine at all), all others are silent.
/// [realEngines] keeps the production engine set (cached clip, flutter_tts,
/// Sarvam, Bhashini) — only for voice-off checks. [speech] replaces the
/// speech recognisers (default: none, so the 🎤 never shows); with
/// [realEngines] the production recognisers are kept too. Motion is reduced
/// so the tree settles.
Future<ProviderContainer> pumpMozhi(
  WidgetTester tester, {
  String? location,
  bool onboarded = true,
  bool voice = false,
  bool voicePlays = true,
  bool deviceVoice = true,
  bool realEngines = false,
  LanguagePack? pack,
  SpeechResolver? speech,
  Map<String, String> settings = const {},
  PackRepository Function(LearningRepository repo)? packRepository,
  List<Override> overrides = const [],
}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final engine = voice ? AudioEngine.auto : AudioEngine.off;
  final repo = InMemoryLearningRepository(
    settings: {'s.onboarded': '$onboarded', 's.engine': engine.name, 's.name': 'Asha', ...settings},
  );
  const silent = SilentAudio();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        learningRepositoryProvider.overrideWithValue(repo),
        if (!realEngines)
          audioEnginesProvider.overrideWithValue(
            AudioResolver(
              cached: silent,
              device: voice && deviceVoice ? FakeDeviceVoice(plays: voicePlays) : silent,
              sarvam: silent,
              bhashini: silent,
              engine: engine,
            ),
          ),
        if (!realEngines || speech != null)
          speechEnginesProvider.overrideWithValue(speech ?? SpeechResolver.unavailable()),
        packRepositoryProvider.overrideWith(
          (ref) =>
              packRepository?.call(ref.watch(learningRepositoryProvider)) ??
              PackRepository(
                bundle: FileAssetBundle(),
                store: ref.watch(learningRepositoryProvider),
                files: MemoryPackFiles(),
                indexUrl: '',
              ),
        ),
        ...overrides,
        if (pack != null) activePackProvider.overrideWith((ref) async => pack),
      ],
      child: const MozhiApp(),
    ),
  );
  await settle(tester);
  final container = ProviderScope.containerOf(tester.element(find.byType(MozhiApp)));
  if (location != null) {
    container.read(routerProvider).go(location);
    await settle(tester);
  }
  return container;
}

/// Pumps a few frames (animations are off; async work completes).
Future<void> settle(WidgetTester tester, {int frames = 8}) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

/// Answers whatever review item is on screen, positively.
Future<void> answerCurrentReviewItem(WidgetTester tester) async {
  if (find.byKey(const Key('flashcard')).evaluate().isNotEmpty) {
    await tapAndSettle(tester, find.byKey(const Key('flashcard')));
    await tapAndSettle(tester, find.text('Got it'));
  } else if (find.text('Trace this letter').evaluate().isNotEmpty) {
    await tapAndSettle(tester, find.text('Next'));
  } else {
    // Multiple choice / listening: pick any option, then move on.
    await tapAndSettle(tester, find.byType(AnswerOption).first);
    await tapAndSettle(tester, find.textContaining('Next'));
  }
}
