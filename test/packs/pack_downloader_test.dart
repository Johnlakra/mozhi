// The pack store's network side lives in core/services/packs (DioPackDownloader),
// injected into PackRepository; lib/data itself never touches the network.
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/services/audio/network_status.dart';
import 'package:mozhi/core/services/packs/pack_downloader.dart';
import 'package:mozhi/data/repositories/memory_learning_repository.dart';
import 'package:mozhi/data/repositories/pack_files.dart';
import 'package:mozhi/data/repositories/pack_repository.dart';

import '../helpers/test_app.dart' show FileAssetBundle;
import 'pack_repository_test.dart' show PackServer, bytesBody, jsonBody;

void main() {
  group('DioPackDownloader', () {
    test('fetchText / fetchBytes with progress', () async {
      final server = PackServer({
        'https://x/i.json': () => jsonBody({'ok': true}),
        'https://x/p.json': () => bytesBody(utf8.encode('hello')),
      });
      final d = DioPackDownloader(
        dio: Dio()..httpClientAdapter = server,
        network: const FixedNetworkStatus(online: true),
      );
      expect(await d.isOnline(), isTrue);
      expect(jsonDecode(await d.fetchText('https://x/i.json', timeout: const Duration(seconds: 1))), {'ok': true});
      final progress = <int>[];
      final bytes = await d.fetchBytes('https://x/p.json', maxBytes: 100, onProgress: (r, _) => progress.add(r));
      expect(utf8.decode(bytes), 'hello');
      expect(progress.last, 5);
    });

    test('over maxBytes → tooLarge; HTTP error → network; cancel → cancelled', () async {
      final gate = Completer<ResponseBody>();
      final server = PackServer({
        'https://x/big': () => bytesBody(List.filled(500, 1)),
        'https://x/slow': () => gate.future,
      });
      final d = DioPackDownloader(
        dio: Dio()..httpClientAdapter = server,
        network: const FixedNetworkStatus(online: true),
      );
      PackErrorKind kindOf(Object e) => (e as PackException).kind;
      await expectLater(
        d.fetchBytes('https://x/big', maxBytes: 100),
        throwsA(predicate((e) => kindOf(e!) == PackErrorKind.tooLarge)),
      );
      await expectLater(
        d.fetchBytes('https://x/missing', maxBytes: 100),
        throwsA(predicate((e) => kindOf(e!) == PackErrorKind.network)),
      );
      final token = PackCancelToken();
      final pending = d.fetchBytes('https://x/slow', maxBytes: 100, cancelToken: token);
      await Future<void>.delayed(Duration.zero);
      token.cancel();
      await expectLater(pending, throwsA(predicate((e) => kindOf(e!) == PackErrorKind.cancelled)));
      final already = PackCancelToken()..cancel();
      await expectLater(
        d.fetchBytes('https://x/big', maxBytes: 1000, cancelToken: already),
        throwsA(predicate((e) => kindOf(e!) == PackErrorKind.cancelled)),
      );
    });

    test('connectivity errors count as offline', () async {
      final d = DioPackDownloader(network: _Throwing());
      expect(await d.isOnline(), isFalse);
    });
  });

  group('PackRepository without a downloader', () {
    test('is offline-only: an index URL falls back to the bundled index; http downloads say offline', () async {
      final repo = PackRepository(
        bundle: FileAssetBundle(),
        store: InMemoryLearningRepository(),
        files: MemoryPackFiles(),
        indexUrl: 'https://packs.example/index.json',
      );
      final index = await repo.index();
      expect(index.source, PackIndexSource.bundled);
      const remote = PackListing(
        id: 'ta-x',
        name: 'Tamil',
        targetLang: 'ta',
        glyph: 'த',
        words: 3,
        url: 'https://packs.example/ta.json',
        sha256: 'abc',
      );
      await expectLater(
        repo.download(remote),
        throwsA(isA<PackException>().having((e) => e.kind, 'kind', PackErrorKind.offline)),
      );
      // The bundled Hindi sample (asset: url) still installs with no network at all.
      final hindi = index.byId('hi-starter')!;
      expect((await repo.download(hindi)).cards, isNotEmpty);
    });
  });

  test('the app provider injects the dio downloader (outside lib/data)', () {
    final c = ProviderContainer(
      overrides: [learningRepositoryProvider.overrideWithValue(InMemoryLearningRepository())],
    );
    addTearDown(c.dispose);
    expect(c.read(packDownloaderProvider), isA<DioPackDownloader>());
    expect(c.read(packRepositoryProvider), isA<PackRepository>());
  });
}

class _Throwing implements NetworkStatus {
  @override
  Stream<void> get changes => const Stream.empty();
  @override
  Future<bool> isOnline() => Future.error(StateError('no plugin'));
}
