// Language packs: index (remote / cached / bundled), download + verify
// (sha256 + schema), cache, import, update, remove. No real network: dio
// talks to a fake adapter; assets are read from disk.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/core/services/audio/network_status.dart';
import 'package:mozhi/core/services/packs/pack_downloader.dart';
import 'package:mozhi/data/models/flashcard.dart';
import 'package:mozhi/data/repositories/memory_learning_repository.dart';
import 'package:mozhi/data/repositories/pack_files.dart';
import 'package:mozhi/data/repositories/pack_repository.dart';
import 'package:mozhi/data/repositories/pack_validator.dart';
import 'package:mozhi/data/srs/fsrs.dart';

import '../helpers/test_app.dart';

/// Fake HTTP: [routes] maps a URL to a response; anything else is a 404.
class PackServer implements HttpClientAdapter {
  PackServer(this.routes);
  final Map<String, FutureOr<ResponseBody> Function()> routes;
  final List<String> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    requests.add(o.uri.toString());
    final route = routes[o.uri.toString()];
    if (route == null) return ResponseBody.fromString('not found', 404);
    final res = route();
    if (cancel != null) {
      return Future.any([Future.value(res), cancel.then<ResponseBody>((_) => throw StateError('cancelled'))]);
    }
    return res;
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody bytesBody(List<int> bytes) => ResponseBody.fromBytes(
  bytes,
  200,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
    Headers.contentLengthHeader: ['${bytes.length}'],
  },
);

ResponseBody jsonBody(Object json) => bytesBody(utf8.encode(jsonEncode(json)));

const online = FixedNetworkStatus(online: true);
const offline = FixedNetworkStatus(online: false);
const indexUrl = 'https://packs.example/v1/index.json';

Map<String, dynamic> samplePack({String id = 'ta-sample', String version = '1.0.0', int cards = 3}) => {
  'pack': {
    'id': id,
    'name': 'Tamil · Sample',
    'targetLang': 'ta',
    'script': 'Tamil',
    'baseLangs': ['en'],
    'version': version,
    'cardCount': cards,
    'license': 'CC-BY-SA-4.0',
  },
  'cards': [
    for (var i = 1; i <= cards; i++)
      {
        'id': i,
        'freqRank': i,
        'category': 'Greeting',
        'front': ['வணக்கம்', 'நன்றி', 'ஆம்', 'இல்லை'][(i - 1) % 4],
        'roman': 'w$i',
        'meanings': {'en': 'word $i'},
        'audio': 'ta/audio/$i.mp3',
        'audioMode': i == 1 ? 'needs' : 'enhances',
        if (i == 1) 'silentVariant': 'reading',
      },
  ],
};

String sha(List<int> bytes) => sha256.convert(bytes).toString();

Map<String, dynamic> indexWith(
  List<int> packBytes, {
  String id = 'ta-sample',
  String? hash,
  String version = '1.0.0',
}) => {
  'version': 1,
  'packs': [
    {
      'id': id,
      'name': 'Tamil',
      'title': 'Tamil · Sample',
      'targetLang': 'ta',
      'glyph': 'த',
      'words': 3,
      'version': version,
      'license': 'CC-BY-SA-4.0',
      'url': 'packs/$id.json', // relative → resolved against the index URL
      'sha256': hash ?? sha(packBytes),
      'sizeBytes': packBytes.length,
    },
    {'id': 'broken-row'}, // malformed rows are skipped, not fatal
  ],
};

PackRepository repoWith({
  PackServer? server,
  NetworkStatus network = online,
  String url = indexUrl,
  MemoryLearningRepository? store,
  PackFiles? files,
}) => PackRepository(
  bundle: FileAssetBundle(),
  store: store ?? MemoryLearningRepository(),
  downloader: DioPackDownloader(dio: Dio()..httpClientAdapter = server ?? PackServer({}), network: network),
  files: files ?? MemoryPackFiles(),
  indexUrl: url,
);

typedef MemoryLearningRepository = InMemoryLearningRepository;

class _AsyncBundle extends FileAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(File(key).readAsBytesSync());
  @override
  Future<String> loadString(String key, {bool cache = true}) async => File(key).readAsStringSync();
}

void main() {
  group('index', () {
    test('no PACK_INDEX_URL → bundled index: Malayalam bundled, Hindi downloadable, others coming soon', () async {
      final index = await repoWith(url: '').index();
      expect(index.source, PackIndexSource.bundled);
      final ml = index.byId('ml-core')!;
      expect(ml.isBundled, isTrue);
      expect(ml.license, 'CC-BY-SA-4.0');
      final hi = index.byId('hi-starter')!;
      expect(hi.isDownloadable, isTrue);
      expect(hi.url, startsWith('asset:'));
      expect(hi.sha256, hasLength(64));
      expect(hi.license, isNotEmpty);
      expect(index.byId('ta-core')!.comingSoon, isTrue);
    });

    test('online → remote index merged over the bundled one; relative urls resolved; copy cached', () async {
      final bytes = utf8.encode(jsonEncode(samplePack()));
      final server = PackServer({indexUrl: () => jsonBody(indexWith(bytes))});
      final files = MemoryPackFiles();
      final index = await repoWith(server: server, files: files).index();
      expect(index.source, PackIndexSource.remote);
      expect(index.packs.first.id, 'ml-core', reason: 'the bundled pack is always listed first');
      expect(index.byId('ml-core')!.isBundled, isTrue);
      expect(index.byId('ta-sample')!.url, 'https://packs.example/v1/packs/ta-sample.json');
      expect(index.byId('hi-starter'), isNotNull, reason: 'bundled-index entries remain available');
      expect(index.byId('broken-row'), isNull);
      expect(files.files.containsKey('index.json'), isTrue);
    });

    test('offline → no request; falls back to the last remote copy, else the bundled index', () async {
      final bytes = utf8.encode(jsonEncode(samplePack()));
      final files = MemoryPackFiles();
      await repoWith(server: PackServer({indexUrl: () => jsonBody(indexWith(bytes))}), files: files).index();

      final server = PackServer({});
      final cached = await repoWith(server: server, network: offline, files: files).index();
      expect(server.requests, isEmpty);
      expect(cached.source, PackIndexSource.cached);
      expect(cached.byId('ta-sample'), isNotNull);

      final fresh = await repoWith(server: server, network: offline).index();
      expect(fresh.source, PackIndexSource.bundled);
      expect(fresh.byId('ml-core')!.isBundled, isTrue);
    });

    test('server error or garbage → bundled index, never throws', () async {
      final down = PackServer({indexUrl: () => ResponseBody.fromString('oops', 500)});
      expect((await repoWith(server: down).index()).source, PackIndexSource.bundled);
      final junk = PackServer({indexUrl: () => ResponseBody.fromString('<html>', 200)});
      expect((await repoWith(server: junk).index()).source, PackIndexSource.bundled);
    });
  });

  group('download + verify', () {
    late List<int> bytes;
    late PackServer server;
    const packUrl = 'https://packs.example/v1/packs/ta-sample.json';

    setUp(() {
      bytes = utf8.encode(jsonEncode(samplePack()));
      server = PackServer({indexUrl: () => jsonBody(indexWith(bytes)), packUrl: () => bytesBody(bytes)});
    });

    test('checksum pass → cached, imported, learnable; progress reported', () async {
      final store = MemoryLearningRepository();
      final files = MemoryPackFiles();
      final repo = repoWith(server: server, store: store, files: files);
      final listing = (await repo.index()).byId('ta-sample')!;
      final progress = <(int, int)>[];
      final pack = await repo.download(listing, onProgress: (r, t) => progress.add((r, t)));

      expect(pack.cards, hasLength(3));
      expect(store.cards('ta-sample'), hasLength(3));
      expect(store.packMeta('ta-sample')!.license, 'CC-BY-SA-4.0');
      expect(files.files['ta-sample.json'], bytes);
      expect(progress.last, (bytes.length, bytes.length));
      // Clips aren't fetched for downloaded packs → no clip paths; modes kept.
      expect(store.cards('ta-sample').every((c) => c.audioPath == null), isTrue);
      expect(store.cards('ta-sample').first.audioMode, AudioMode.needs);
      expect((await repo.load('ta-sample')).cards, hasLength(3));
    });

    test('checksum fail → rejected, nothing stored or cached', () async {
      final store = MemoryLearningRepository();
      final files = MemoryPackFiles();
      final tampered = utf8.encode(jsonEncode(samplePack(cards: 2)));
      final evil = PackServer({
        indexUrl: () => jsonBody(indexWith(bytes)), // index hash is for the real file
        packUrl: () => bytesBody(tampered),
      });
      final repo = repoWith(server: evil, store: store, files: files);
      final listing = (await repo.index()).byId('ta-sample')!;
      await expectLater(
        repo.download(listing),
        throwsA(isA<PackException>().having((e) => e.kind, 'kind', PackErrorKind.checksum)),
      );
      expect(store.packMeta('ta-sample'), isNull);
      expect(files.files, isNot(contains('ta-sample.json')));
    });

    test('schema rejection: right checksum but not a valid pack → invalid', () async {
      final bad = utf8.encode(
        jsonEncode({
          'pack': {'id': 'ta-sample'},
          'cards': [],
        }),
      );
      final s = PackServer({indexUrl: () => jsonBody(indexWith(bad)), packUrl: () => bytesBody(bad)});
      final store = MemoryLearningRepository();
      final repo = repoWith(server: s, store: store);
      final listing = (await repo.index()).byId('ta-sample')!;
      await expectLater(
        repo.download(listing),
        throwsA(isA<PackException>().having((e) => e.kind, 'kind', PackErrorKind.invalid)),
      );
      expect(store.installedPacks(), isEmpty);
    });

    test('file for a different pack id → invalid', () async {
      final other = utf8.encode(jsonEncode(samplePack(id: 'something-else')));
      final s = PackServer({indexUrl: () => jsonBody(indexWith(other)), packUrl: () => bytesBody(other)});
      final repo = repoWith(server: s);
      await expectLater(
        repo.download((await repo.index()).byId('ta-sample')!),
        throwsA(isA<PackException>().having((e) => e.kind, 'kind', PackErrorKind.invalid)),
      );
    });

    test('offline → friendly offline error, no request; HTTP error → network', () async {
      final listing = (await repoWith(server: server).index()).byId('ta-sample')!;
      final quiet = PackServer({});
      await expectLater(
        repoWith(server: quiet, network: offline).download(listing),
        throwsA(isA<PackException>().having((e) => e.kind, 'kind', PackErrorKind.offline)),
      );
      expect(quiet.requests, isEmpty);
      await expectLater(
        repoWith(server: PackServer({packUrl: () => ResponseBody.fromString('no', 503)})).download(listing),
        throwsA(isA<PackException>().having((e) => e.kind, 'kind', PackErrorKind.network)),
      );
    });

    test('pause (cancel) → cancelled; resuming downloads it', () async {
      final gate = Completer<ResponseBody>();
      final slow = PackServer({packUrl: () => gate.future});
      final store = MemoryLearningRepository();
      final repo = repoWith(server: slow, store: store);
      final listing = (await repoWith(server: server).index()).byId('ta-sample')!;
      final token = PackCancelToken();
      final pending = repo.download(listing, cancelToken: token);
      await Future<void>.delayed(Duration.zero);
      token.cancel();
      await expectLater(pending, throwsA(isA<PackException>().having((e) => e.kind, 'k', PackErrorKind.cancelled)));
      expect(store.installedPacks(), isEmpty);

      final resumed = repoWith(server: server, store: store);
      await resumed.download(listing);
      expect(store.cards('ta-sample'), hasLength(3));
    });

    test('the bundled Hindi sample downloads from its asset source and verifies', () async {
      final store = MemoryLearningRepository();
      final repo = repoWith(url: '', store: store);
      final hi = (await repo.index()).byId('hi-starter')!;
      final pack = await repo.download(hi);
      expect(pack.meta.targetLang, 'hi');
      expect(pack.cards.length, inInclusiveRange(20, 40));
      expect(pack.cards.every((c) => c.freqRank < 9999), isTrue);
      expect(pack.cards.first.front, 'नमस्ते');
      expect(pack.meta.attribution, isNotEmpty);
    });

    test('a pack whose index hash does not match its asset is refused', () async {
      // A truly async bundle (like rootBundle) so the error surfaces through the future.
      final repo = PackRepository(bundle: _AsyncBundle(), store: MemoryLearningRepository(), indexUrl: '');
      final hi = (await repo.index()).byId('hi-starter')!;
      final wrong = PackListing(
        id: hi.id,
        name: hi.name,
        targetLang: hi.targetLang,
        glyph: hi.glyph,
        words: hi.words,
        url: hi.url,
        sha256: '0' * 64,
      );
      await expectLater(
        repo.download(wrong),
        throwsA(isA<PackException>().having((e) => e.kind, 'k', PackErrorKind.checksum)),
      );
    });
  });

  group('update, remove, offline reload', () {
    test('a new version keeps FSRS progress; removing archives it; reinstalling restores it', () async {
      final v1 = utf8.encode(jsonEncode(samplePack()));
      final v2 = utf8.encode(jsonEncode(samplePack(version: '1.1.0')));
      const url = 'https://packs.example/v1/packs/ta-sample.json';
      final store = MemoryLearningRepository();
      final files = MemoryPackFiles();
      var current = v1;
      final server = PackServer({indexUrl: () => jsonBody(indexWith(current)), url: () => bytesBody(current)});
      final repo = repoWith(server: server, store: store, files: files);
      await repo.download((await repo.index()).byId('ta-sample')!);

      final state = Fsrs().review(const MemoryState(), Rating.good, DateTime(2026, 1, 1));
      await store.saveMemoryState('ta-sample:2', state);

      current = v2;
      await repo.download((await repo.index(refresh: true)).byId('ta-sample')!);
      expect(store.packMeta('ta-sample')!.version, '1.1.0');
      expect(store.memoryStates()['ta-sample:2']!.reps, state.reps, reason: 'update never wipes progress');

      await repo.remove('ta-sample');
      expect(store.packMeta('ta-sample'), isNull);
      expect(store.cards('ta-sample'), isEmpty);
      expect(files.files, isNot(contains('ta-sample.json')));
      expect(store.memoryStates(), isNot(contains('ta-sample:2')));

      await repo.download((await repo.index()).byId('ta-sample')!);
      expect(store.memoryStates()['ta-sample:2']!.reps, state.reps, reason: 'reinstall restores archived progress');
    });

    test('bundled Malayalam cannot be removed', () async {
      final store = MemoryLearningRepository();
      final repo = repoWith(url: '', store: store);
      await repo.load('ml-core');
      await expectLater(
        repo.remove('ml-core'),
        throwsA(isA<PackException>().having((e) => e.kind, 'k', PackErrorKind.builtIn)),
      );
      expect(store.cards('ml-core'), hasLength(247));
    });

    test('a downloaded pack reloads offline from the file cache if the store lost it', () async {
      final files = MemoryPackFiles();
      final first = repoWith(url: '', files: files);
      await first.download((await first.index()).byId('hi-starter')!);

      final freshStore = MemoryLearningRepository();
      final later = repoWith(url: '', store: freshStore, files: files, network: offline);
      final pack = await later.load('hi-starter');
      expect(pack.cards, isNotEmpty);
      expect(freshStore.packMeta('hi-starter'), isNotNull);
    });

    test('DiskPackFiles writes atomically, reads back, deletes; rejects path tricks', () async {
      final dir = await Directory.systemTemp.createTemp('mozhi_packs');
      addTearDown(() => dir.delete(recursive: true));
      final files = DiskPackFiles(root: () async => dir);
      await files.write('x.json', [1, 2, 3]);
      expect(await files.read('x.json'), [1, 2, 3]);
      expect(File('${dir.path}/x.json.part').existsSync(), isFalse);
      await files.delete('x.json');
      expect(await files.read('x.json'), isNull);
      expect(() => files.write('../evil', [1]), throwsArgumentError);
    });
  });

  group('schema + custom JSON import', () {
    test('rejects malformed packs with readable reasons', () {
      expect(PackValidator.problems('nope'), isNotEmpty);
      expect(PackValidator.problems({'pack': {}}).join(), contains('cards'));
      final p = samplePack();
      expect(PackValidator.problems(p), isEmpty);

      List<String> withCard(Map<String, dynamic> card) => PackValidator.problems({
        'pack': p['pack'],
        'cards': [card],
      });
      expect(withCard({'id': 1, 'front': 'x'}).join(), contains('meaning'));
      expect(
        withCard({
          'id': 1,
          'meanings': {'en': 'x'},
        }).join(),
        contains('front'),
      );
      expect(
        withCard({
          'id': 'a',
          'front': 'x',
          'meanings': {'en': 'x'},
        }).join(),
        contains('id'),
      );
      expect(
        withCard({
          'id': 1,
          'front': 'x',
          'meanings': {'en': 'x'},
          'audioMode': 'loud',
        }).join(),
        contains('audioMode'),
      );
      expect(
        withCard({
          'id': 1,
          'front': 'x',
          'meanings': {'en': 'x'},
          'audio': '../../etc',
        }).join(),
        contains('audio'),
      );
      expect(
        PackValidator.problems({
          'pack': {...p['pack'] as Map, 'id': 'Bad Id!'},
          'cards': p['cards'],
        }).join(),
        contains('pack.id'),
      );
      expect(
        PackValidator.problems({
          'pack': p['pack'],
          'cards': [
            {
              'id': 1,
              'front': 'a',
              'meanings': {'en': 'a'},
            },
            {
              'id': 1,
              'front': 'b',
              'meanings': {'en': 'b'},
            },
          ],
        }).join(),
        contains('repeats'),
      );
      expect(() => PackValidator.parse('{broken'), throwsFormatException);
    });

    test('valid JSON → queryable cards, all `enhances`, no clips; invalid → nothing stored', () async {
      final store = MemoryLearningRepository();
      final repo = repoWith(url: '', store: store);
      await expectLater(repo.import('{"pack": {}}'), throwsFormatException);
      expect(store.installedPacks(), isEmpty);

      final pack = await repo.import(jsonEncode(samplePack(id: 'my-tamil')));
      expect(pack.cards.every((c) => c.audioMode == AudioMode.enhances && c.audioPath == null), isTrue);
      expect(store.cardsInCategory('my-tamil', 'Greeting'), hasLength(3));
      expect(store.packMeta('my-tamil')!.audioIncluded, isFalse);
    });

    test("a custom deck can't take a store pack's id", () async {
      final repo = repoWith(url: '');
      await expectLater(repo.import(jsonEncode(samplePack(id: 'hi-starter'))), throwsFormatException);
      await expectLater(repo.import(jsonEncode(samplePack(id: 'ml-core'))), throwsFormatException);
    });
  });
}
