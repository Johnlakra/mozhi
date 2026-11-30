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
import 'package:mozhi/data/models/language_pack.dart';
import 'package:mozhi/data/repositories/memory_learning_repository.dart';
import 'package:mozhi/data/repositories/pack_repository.dart';
import 'package:mozhi/features/learn/widgets/answer_option.dart';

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

/// Pumps the whole app. Voice is OFF by default; audio backends are always
/// silent (no plugins, no network). Motion is reduced so the tree settles.
Future<ProviderContainer> pumpMozhi(
  WidgetTester tester, {
  String? location,
  bool onboarded = true,
  bool voice = false,
  LanguagePack? pack,
  Map<String, String> settings = const {},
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
        audioServiceProvider.overrideWithValue(
          AudioResolver(cached: silent, device: silent, sarvam: silent, bhashini: silent, engine: engine),
        ),
        packRepositoryProvider.overrideWith(
          (ref) => PackRepository(bundle: FileAssetBundle(), store: ref.watch(learningRepositoryProvider)),
        ),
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
