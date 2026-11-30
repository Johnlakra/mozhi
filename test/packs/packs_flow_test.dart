// "Learn any language", end to end: a second pack downloads and becomes
// learnable with the same screens; the active language drives Home / Learn /
// Review; each pack keeps its own progress; custom decks import. Voice off,
// no network.
import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart' show sha256;
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mozhi/common/widgets/mozhi_widgets.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/router/app_router.dart';
import 'package:mozhi/core/services/audio/audio_service.dart';
import 'package:mozhi/core/services/audio/network_status.dart';
import 'package:mozhi/core/services/packs/pack_downloader.dart';
import 'package:mozhi/data/models/flashcard.dart';
import 'package:mozhi/data/repositories/memory_learning_repository.dart';
import 'package:mozhi/data/repositories/pack_files.dart';
import 'package:mozhi/data/repositories/pack_repository.dart';
import 'package:mozhi/data/srs/fsrs.dart';
import 'package:mozhi/features/home/home_screen.dart';
import 'package:mozhi/features/packs/import_providers.dart';
import 'package:mozhi/features/packs/packs_providers.dart';

import '../helpers/test_app.dart';
import 'pack_repository_test.dart' show PackServer, bytesBody, jsonBody, samplePack;

Future<void> scrollTo(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).last);
  await tester.pump();
}

Iterable<String> visibleScriptTexts() => find.byType(ScriptText).evaluate().map((e) => (e.widget as ScriptText).text);

void main() {
  setUpOffline();

  test('switching the active language switches the due queue; progress stays per pack', () async {
    var now = DateTime(2026, 3, 1, 9);
    final repo = InMemoryLearningRepository(settings: {'s.onboarded': 'true', 's.engine': 'off'});
    const silent = SilentAudio();
    final c = ProviderContainer(
      overrides: [
        learningRepositoryProvider.overrideWithValue(repo),
        audioEnginesProvider.overrideWithValue(
          AudioResolver(cached: silent, device: silent, sarvam: silent, bhashini: silent, engine: AudioEngine.off),
        ),
        packRepositoryProvider.overrideWith((ref) => testPackRepository(ref.watch(learningRepositoryProvider))),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(c.dispose);
    c.listen(sessionProvider(null), (_, _) {});

    final ml = await c.read(sessionProvider(null).future);
    expect(ml, isNotEmpty);
    expect(ml.every((q) => q.card.packId == 'ml-core'), isTrue);

    final hiListing = (await c.read(packIndexProvider.future)).byId('hi-starter')!;
    expect(await c.read(downloadsProvider.notifier).start(hiListing), isTrue);
    expect(c.read(installedListingsProvider).map((l) => l.id), containsAll(['ml-core', 'hi-starter']));

    // One review in each language, then come back when both are due.
    final mlCard = (await c.read(activePackProvider.future)).cards.firstWhere((c) => c.category == 'Greeting');
    await c.read(learningProvider.notifier).rate(mlCard, Rating.good);
    await c.read(packControllerProvider).switchTo('hi-starter');
    final hiPack = await c.read(activePackProvider.future);
    expect(hiPack.meta.id, 'hi-starter');
    await c.read(learningProvider.notifier).rate(hiPack.cards.first, Rating.good);

    expect(c.read(packProgressProvider('hi-starter')).learning + c.read(packProgressProvider('hi-starter')).known, 1);
    expect(c.read(packProgressProvider('ml-core')).learning + c.read(packProgressProvider('ml-core')).known, 1);

    now = now.add(const Duration(days: 30));
    c.invalidate(sessionProvider(null));
    final hiQueue = await c.read(sessionProvider(null).future);
    expect(hiQueue.every((q) => q.card.packId == 'hi-starter'), isTrue);
    expect(hiQueue.where((q) => !q.isNew).map((q) => q.card.key), ['hi-starter:1']);

    await c.read(packControllerProvider).switchTo('ml-core');
    final mlQueue = await c.read(sessionProvider(null).future);
    expect(mlQueue.every((q) => q.card.packId == 'ml-core'), isTrue);
    expect(mlQueue.where((q) => !q.isNew).map((q) => q.card.key), [mlCard.key]);
    expect(repo.setting('s.pack'), 'ml-core', reason: 'the active language is persisted in settings');
  });

  testWidgets('a second pack downloads from the store and its cards appear in review', (tester) async {
    final container = await pumpMozhi(tester, location: '/packs');
    expect(find.byKey(const Key('pack-hi-starter')), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('pack-hi-starter')));
    expect(find.text('Available to download'), findsOneWidget);
    await scrollTo(tester, find.textContaining('Download ·'));
    await tapAndSettle(tester, find.textContaining('Download ·'));

    await scrollTo(tester, find.text('Learn Hindi'));
    expect(find.text('Remove from device'), findsOneWidget);
    await tapAndSettle(tester, find.text('Learn Hindi'));
    expect(container.read(settingsProvider).packId, 'hi-starter');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('of 30 words known'), findsOneWidget);

    container.read(routerProvider).go('/review');
    await settle(tester);
    final hiFronts = container.read(learningRepositoryProvider).cards('hi-starter').map((c) => c.front).toSet();
    expect(visibleScriptTexts().any(hiFronts.contains), isTrue, reason: 'a Hindi card is on screen');
    expect(visibleScriptTexts().any((t) => AppTypographyProbe.isMalayalam(t)), isFalse);

    await answerCurrentReviewItem(tester);
    final states = container.read(learningProvider).states.keys;
    expect(states.any((k) => k.startsWith('hi-starter:')), isTrue);
    expect(states.any((k) => k.startsWith('ml-core:')), isFalse);
  });

  testWidgets('Home language chip switches between packs on the device', (tester) async {
    final container = await pumpMozhi(tester, location: '/home');
    final hi = (await container.read(packIndexProvider.future)).byId('hi-starter')!;
    await container.read(downloadsProvider.notifier).start(hi);
    await settle(tester);

    await tapAndSettle(tester, find.byKey(const Key('language-switch')));
    expect(find.text('Your languages'), findsOneWidget);
    await tapAndSettle(tester, find.text('Hindi · Starter'));
    expect(container.read(settingsProvider).packId, 'hi-starter');
    expect(find.text('of 30 words known'), findsOneWidget);
    expect(
      find.textContaining('Namaste').evaluate().isNotEmpty || find.textContaining('Suprabhāt').evaluate().isNotEmpty,
      isTrue,
    );

    await tapAndSettle(tester, find.byKey(const Key('language-switch')));
    await tapAndSettle(tester, find.text('Malayalam · Core'));
    expect(container.read(settingsProvider).packId, 'ml-core');
    expect(find.text('of 247 words known'), findsOneWidget);
  });

  testWidgets('removing a downloaded pack: Malayalam takes over; Malayalam itself has no remove', (tester) async {
    final container = await pumpMozhi(tester, location: '/packs/ml-core');
    await scrollTo(tester, find.text('Keep learning'));
    expect(find.text('Remove from device'), findsNothing);

    final hi = (await container.read(packIndexProvider.future)).byId('hi-starter')!;
    await container.read(downloadsProvider.notifier).start(hi);
    await container.read(packControllerProvider).switchTo('hi-starter');
    container.read(routerProvider).go('/packs');
    await settle(tester);
    await tapAndSettle(tester, find.byKey(const Key('pack-hi-starter')));
    await scrollTo(tester, find.text('Remove from device'));
    await tapAndSettle(tester, find.text('Remove from device'));
    await tapAndSettle(tester, find.text('Remove'));
    expect(container.read(settingsProvider).packId, 'ml-core');
    expect(container.read(learningRepositoryProvider).packMeta('hi-starter'), isNull);
  });

  testWidgets('core screens never touch the pack server, even with PACK_INDEX_URL set', (tester) async {
    final server = PackServer({});
    final container = await pumpMozhi(
      tester,
      location: '/home',
      packRepository: (store) => PackRepository(
        bundle: FileAssetBundle(),
        store: store,
        downloader: DioPackDownloader(
          dio: Dio()..httpClientAdapter = server,
          network: const FixedNetworkStatus(online: true),
        ),
        files: MemoryPackFiles(),
        indexUrl: 'https://packs.example/index.json',
      ),
    );
    expect(find.byKey(const Key('language-switch')), findsOneWidget);
    for (final route in ['/learn', '/review', '/grow']) {
      container.read(routerProvider).go(route);
      await settle(tester);
    }
    expect(server.requests, isEmpty);

    container.read(routerProvider).go('/packs'); // the store is where the index is fetched
    await settle(tester);
    expect(server.requests, ['https://packs.example/index.json']);
    expect(find.byKey(const Key('pack-hi-starter')), findsOneWidget, reason: 'server 404 → bundled index');
  });

  testWidgets('download progress with pause and resume (slow fake server)', (tester) async {
    final bytes = utf8.encode(jsonEncode(samplePack()));
    const indexUrl = 'https://packs.example/index.json';
    const packUrl = 'https://packs.example/ta-sample.json';
    var gate = Completer<ResponseBody>();
    final server = PackServer({
      indexUrl: () => jsonBody({
        'packs': [
          {
            'id': 'ta-sample',
            'name': 'Tamil',
            'title': 'Tamil · Sample',
            'targetLang': 'ta',
            'words': 3,
            'url': packUrl,
            'sha256': sha256.convert(bytes).toString(),
            'sizeBytes': bytes.length,
            'license': 'CC-BY-SA-4.0',
          },
        ],
      }),
      packUrl: () => gate.future,
    });
    final container = await pumpMozhi(
      tester,
      location: '/packs/ta-sample',
      packRepository: (store) => PackRepository(
        bundle: FileAssetBundle(),
        store: store,
        downloader: DioPackDownloader(
          dio: Dio()..httpClientAdapter = server,
          network: const FixedNetworkStatus(online: true),
        ),
        files: MemoryPackFiles(),
        indexUrl: indexUrl,
      ),
    );
    await scrollTo(tester, find.textContaining('Download ·'));
    await tapAndSettle(tester, find.textContaining('Download ·'));
    expect(find.textContaining('Downloading'), findsOneWidget);
    await tapAndSettle(tester, find.text('Pause'));
    expect(find.textContaining('Paused'), findsOneWidget);
    expect(container.read(learningRepositoryProvider).packMeta('ta-sample'), isNull);

    gate = Completer<ResponseBody>()..complete(bytesBody(bytes));
    await tapAndSettle(tester, find.text('Resume'));
    await scrollTo(tester, find.text('Learn Tamil'));
    expect(container.read(learningRepositoryProvider).cards('ta-sample'), hasLength(3));
  });

  group('import screen', () {
    testWidgets('Anki/CSV paste → map fields → cards added as `enhances` and learnable', (tester) async {
      final container = await pumpMozhi(tester, location: '/packs/import');
      await tester.enterText(
        find.byKey(const Key('import-text')),
        'word,meaning,reading\nവെള്ളം,water,veḷḷam\nചായ,tea,chāya\nവീട്,house,vīṭ\n',
      );
      await tapAndSettle(tester, find.text('Import'));
      expect(find.text('Match the columns'), findsOneWidget);
      expect(
        find.text('3 rows found. Tell Kili which column is which — only Front and Back are needed.'),
        findsOneWidget,
      );
      expect(visibleScriptTexts(), contains('വെള്ളം'));

      await tester.enterText(find.byKey(const Key('import-name')), 'Kitchen words');
      await scrollTo(tester, find.text('Add 3 cards'));
      await tapAndSettle(tester, find.text('Add 3 cards'));
      expect(find.textContaining('Added "Kitchen words" with 3 cards'), findsOneWidget);

      final repo = container.read(learningRepositoryProvider);
      final cards = repo.cards('my-kitchen-words');
      expect(cards.map((c) => c.front), ['വെള്ളം', 'ചായ', 'വീട്']);
      expect(cards.first.roman, 'veḷḷam');
      expect(cards.every((c) => c.audioMode == AudioMode.enhances && c.audioPath == null), isTrue);
      expect(repo.packMeta('my-kitchen-words')!.targetLang, 'ml');

      await tapAndSettle(tester, find.text('Learn this deck'));
      expect(container.read(settingsProvider).packId, 'my-kitchen-words');
      expect(find.text('of 3 words known'), findsOneWidget);
    });

    testWidgets('file picker: .apkg gets guidance; a JSON file is validated and added', (tester) async {
      PickedDeckFile? next = (name: 'deck.apkg', text: '');
      final container = await pumpMozhi(
        tester,
        location: '/packs/import',
        overrides: [deckFilePickerProvider.overrideWithValue(() async => next)],
      );
      await tapAndSettle(tester, find.text('Choose a file'));
      expect(find.textContaining('Notes in Plain Text'), findsWidgets);

      next = (name: 'tamil.json', text: jsonEncode(samplePack(id: 'my-tamil')));
      await tapAndSettle(tester, find.text('Choose a file'));
      expect(find.textContaining('Added "Tamil · Sample" with 3 cards'), findsOneWidget);
      final cards = container.read(learningRepositoryProvider).cards('my-tamil');
      expect(cards.any((c) => c.audioMode == AudioMode.needs), isFalse, reason: 'imported decks never need audio');
    });

    testWidgets('invalid files fail gracefully with a reason', (tester) async {
      final container = await pumpMozhi(tester, location: '/packs/import');
      await tester.enterText(find.byKey(const Key('import-text')), '{"pack": {"id": "x"}, "cards": []}');
      await tapAndSettle(tester, find.text('Import'));
      expect(find.textContaining("doesn't look like a Mozhi pack yet"), findsOneWidget);
      expect(find.textContaining('no cards'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('import-text')), 'only one column here');
      await tapAndSettle(tester, find.text('Import'));
      expect(find.textContaining("couldn't read that as a deck"), findsOneWidget);
      expect(container.read(learningRepositoryProvider).installedPacks().map((m) => m.id), ['ml-core']);
    });
  });
}

/// Tiny helper: is [text] Malayalam script?
abstract final class AppTypographyProbe {
  static bool isMalayalam(String text) => text.runes.any((r) => r >= 0x0D00 && r <= 0x0D7F);
}
