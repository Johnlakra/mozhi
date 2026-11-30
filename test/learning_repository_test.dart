// Persistence contract: the same suite runs against the in-memory store and,
// when the Isar native library is available on the host, the real Isar store.
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mozhi/core/services/audio/audio_service.dart';
import 'package:mozhi/data/models/flashcard.dart';
import 'package:mozhi/data/models/language_pack.dart';
import 'package:mozhi/data/repositories/isar_learning_repository.dart';
import 'package:mozhi/data/repositories/learning_repository.dart';
import 'package:mozhi/data/repositories/memory_learning_repository.dart';
import 'package:mozhi/data/repositories/pack_repository.dart';
import 'package:mozhi/data/repositories/progress_store.dart';
import 'package:mozhi/data/repositories/settings_store.dart';
import 'package:mozhi/data/srs/fsrs.dart';
import 'package:mozhi/data/srs/review_queue.dart';

/// Serves the real bundled pack from disk (tests run from the project root).
class _DiskBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(await File(key).readAsBytes());
}

/// Finds `libisar` shipped by isar_community_flutter_libs in the pub cache, so
/// the Isar store can be tested on the host without any download.
String? _isarHostLibrary() {
  final config = File('.dart_tool/package_config.json');
  if (!config.existsSync()) return null;
  final packages = (jsonDecode(config.readAsStringSync()) as Map)['packages'] as List;
  final entry = packages.cast<Map>().where((p) => p['name'] == 'isar_community_flutter_libs').firstOrNull;
  if (entry == null) return null;
  final root = Uri.parse('${(entry['rootUri'] as String).replaceAll(RegExp(r'/$'), '')}/');
  final base = root.isAbsolute ? root : config.uri.resolveUri(root);
  final rel = switch (Abi.current()) {
    Abi.macosArm64 || Abi.macosX64 => 'macos/libisar.dylib',
    Abi.linuxX64 => 'linux/libisar.so',
    Abi.windowsX64 => 'windows/libisar.dll',
    _ => null,
  };
  if (rel == null) return null;
  final path = base.resolve(rel).toFilePath();
  return File(path).existsSync() ? path : null;
}

LanguagePack _tinyPack({String version = '1.0.0', String front = 'നമസ്കാരം'}) => LanguagePack.fromJson({
  'pack': {'id': 'tiny', 'name': 'Tiny', 'targetLang': 'ml', 'version': version, 'cardCount': 2},
  'cards': [
    {
      'id': 1,
      'freqRank': 2,
      'category': 'Greeting',
      'front': front,
      'roman': 'namaskāram',
      'meanings': {'en': 'hello', 'hi': 'नमस्ते'},
      'examples': [
        {'ml': 'ചേച്ചി, നമസ്കാരം!', 'en': 'Hello, sister!'},
      ],
      'tags': ['survival', 'milestone:greet'],
    },
    {
      'id': 2,
      'freqRank': 1,
      'category': 'Listening',
      'front': 'കേൾക്കൂ',
      'meanings': {'en': 'listen'},
      'audioMode': 'needs',
      'silentVariant': 'reading',
    },
  ],
});

void main() {
  final t0 = DateTime(2026, 3, 1, 9);

  void contract(String name, Future<LearningRepository> Function() create, {Object? skip}) {
    group(name, skip: skip, () {
      late LearningRepository repo;
      setUp(() async => repo = await create());

      test('importing ml-core.json yields 247 cards queryable by tag and category', () async {
        final packs = PackRepository(bundle: _DiskBundle(), store: repo);
        final pack = await packs.load('ml-core');
        expect(pack.cards, hasLength(247));
        expect(repo.cards('ml-core'), hasLength(247));
        expect(repo.packMeta('ml-core')!.cardCount, 247);

        final raw = (jsonDecode(File('assets/packs/ml-core.json').readAsStringSync()) as Map)['cards'] as List;
        int countWhere(bool Function(Map c) f) => raw.cast<Map>().where(f).length;
        final vowels = repo.cardsInCategory('ml-core', 'Vowel');
        expect(vowels, hasLength(countWhere((c) => c['category'] == 'Vowel')));
        expect(vowels, isNotEmpty);
        expect(vowels.every((c) => c.category == 'Vowel'), isTrue);
        final read = repo.cardsWithTag('ml-core', 'milestone:read');
        expect(read, hasLength(countWhere((c) => (c['tags'] as List? ?? const []).contains('milestone:read'))));
        expect(read, isNotEmpty);

        // Content survives storage exactly.
        final first = repo.cards('ml-core').first;
        expect(first.front, raw.first['front']);
        expect(first.meanings['en'], (raw.first['meanings'] as Map)['en']);
        expect(first.audioMode, AudioMode.enhances);
      });

      test('card fields round-trip, including examples and silent variant', () async {
        await repo.importPack(_tinyPack());
        final cards = repo.cards('tiny');
        expect(cards.map((c) => c.id), [1, 2]);
        expect(cards[0].meanings, {'en': 'hello', 'hi': 'नमस्ते'});
        expect(cards[0].examples.single.target, 'ചേച്ചി, നമസ്കാരം!');
        expect(cards[0].tags, ['survival', 'milestone:greet']);
        expect(cards[1].audioMode, AudioMode.needs);
        expect(cards[1].silentVariant, ExerciseType.flashcard);
        expect(repo.cardsWithTag('tiny', 'survival').single.id, 1);
      });

      test('memory state persists and survives a pack re-import', () async {
        await repo.importPack(_tinyPack());
        final store = ProgressStore(repo);
        final card = repo.cards('tiny').first;
        final s = await store.review(card, Rating.good, t0);
        expect(repo.memoryStates()[card.key]!.stability, s.stability);
        expect(repo.memoryStates()[card.key]!.due!.isAtSameMomentAs(s.due!), isTrue);

        await repo.importPack(_tinyPack(version: '1.1.0', front: 'നമസ്കാരം!'));
        expect(repo.cards('tiny').first.front, 'നമസ്കാരം!');
        expect(repo.memoryStates()[card.key]!.reps, 1);
        expect(repo.memoryStates().containsKey(repo.cards('tiny')[1].key), isFalse);
      });

      test('removePack deletes one pack (cards, state, meta) and leaves others + logs alone', () async {
        await repo.importPack(_tinyPack());
        await repo.importPack(
          LanguagePack.fromJson({
            'pack': {'id': 'other', 'name': 'Other', 'targetLang': 'hi', 'version': '1.0.0', 'cardCount': 1},
            'cards': [
              {
                'id': 1,
                'front': 'नमस्ते',
                'meanings': {'en': 'hello'},
              },
            ],
          }),
        );
        final store = ProgressStore(repo);
        await store.review(repo.cards('tiny').first, Rating.good, t0);
        await store.review(repo.cards('other').first, Rating.good, t0);

        await repo.removePack('tiny');
        expect(repo.packMeta('tiny'), isNull);
        expect(repo.cards('tiny'), isEmpty);
        expect(repo.installedPacks().map((m) => m.id), ['other']);
        expect(repo.memoryStates().keys, ['other:1']);
        expect(repo.reviewLogs(packId: 'tiny'), hasLength(1), reason: 'history is kept');
        expect(repo.deckProgress('tiny').xp, greaterThan(0));
      });

      test('saving state for an unknown card fails loudly', () async {
        expect(() => repo.saveMemoryState('nope:1', const MemoryState()), throwsStateError);
      });

      test('reviews write logs, deck progress, streak and the new-card count', () async {
        await repo.importPack(_tinyPack());
        final store = ProgressStore(repo);
        final cards = repo.cards('tiny');
        await store.review(cards[0], Rating.good, t0);
        await store.review(cards[1], Rating.again, t0.add(const Duration(minutes: 1)));
        await store.review(cards[1], Rating.good, t0.add(const Duration(minutes: 15)));

        expect(store.newCardsSeenToday('tiny', t0), 2);
        expect(store.todayCount(t0), 3);
        expect(store.xp, 10 + 4 + 10);
        expect(store.streak, 1);
        final logs = repo.reviewLogs(cardKey: cards[1].key);
        expect(logs.map((l) => l.rating), [Rating.again, Rating.good]);
        expect(logs.first.wasNew, isTrue);
        expect(logs.last.wasNew, isFalse);
        expect(logs.every((l) => l.id != null), isTrue);
        expect(repo.reviewLogs(packId: 'tiny'), hasLength(3));

        // Next day: counters roll over, streak continues.
        final t1 = t0.add(const Duration(days: 1));
        expect(store.newCardsSeenToday('tiny', t1), 0);
        await store.recordSpoken(t1, packId: 'tiny');
        expect(store.streak, 2);
        expect(store.todayCount(t1), 1);
        expect(store.spokenCount, 1);
        // A skipped day resets it.
        await store.recordSpoken(t1.add(const Duration(days: 2)), packId: 'tiny');
        expect(store.streak, 1);
      });

      test('settings round-trip through the Setting collection', () async {
        final settings = SettingsStore(repo);
        expect(settings.load().onboarded, isFalse);
        await settings.save(
          settings.load().copyWith(
            onboarded: true,
            goal: DailyGoal.serious,
            engine: AudioEngine.off,
            interests: {'food', 'travel'},
            name: 'Anu',
          ),
        );
        final back = settings.load();
        expect(back.onboarded, isTrue);
        expect(back.goal, DailyGoal.serious);
        expect(back.voiceEnabled, isFalse);
        expect(back.interests, {'food', 'travel'});
        expect(back.name, 'Anu');
        await repo.putSetting('s.name', null);
        expect(settings.load().name, 'Learner');
      });

      test('voice off: a session built from stored cards never needs audio', () async {
        await repo.importPack(_tinyPack());
        final q = const ReviewQueueBuilder().build(
          cards: repo.cards('tiny'),
          states: repo.memoryStates(),
          now: t0,
          newCardsPerDay: 10,
          audioEnabled: false,
        );
        expect(q, hasLength(2));
        expect(q.every((i) => !i.needsAudio), isTrue);
        expect(q.firstWhere((i) => i.card.id == 2).isSilentVariant, isTrue);
      });
    });
  }

  contract('InMemoryLearningRepository', () async => InMemoryLearningRepository());

  final lib = _isarHostLibrary();
  Directory? dir;
  var opened = 0;
  contract('IsarLearningRepository', () async {
    await Isar.initializeIsarCore(libraries: {Abi.current(): lib!});
    dir ??= await Directory.systemTemp.createTemp('mozhi_isar_test');
    final repo = await IsarLearningRepository.open(directory: dir!.path, name: 'test${opened++}');
    addTearDown(repo.close);
    return repo;
  }, skip: lib == null ? 'Isar native library not found on this host' : null);
  tearDownAll(() async {
    if (dir != null && dir!.existsSync()) await dir!.delete(recursive: true);
  });
}
