// The optional voice layer: fallback order, key-missing behaviour, master OFF,
// disk caching and timeouts. No real network, no platform plugins.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/core/providers.dart';
import 'package:mozhi/core/services/audio/audio_cache.dart';
import 'package:mozhi/core/services/audio/audio_service.dart';
import 'package:mozhi/core/services/audio/clip_player.dart';
import 'package:mozhi/core/services/audio/local_audio.dart';
import 'package:mozhi/core/services/audio/network_status.dart';
import 'package:mozhi/core/services/audio/remote_audio.dart';
import 'package:mozhi/data/models/language_pack.dart';
import 'package:mozhi/data/repositories/memory_learning_repository.dart';

/// Test double: configurable availability / success / failure / hang.
class FakeAudio implements AudioService {
  FakeAudio(this.name, {this.can = true, this.plays = true, this.throws = false, this.hangs = false});

  @override
  final String name;
  final bool can;
  final bool plays;
  final bool throws;
  final bool hangs;
  final List<String> calls = [];

  Future<bool> _answer(String call, bool value) async {
    calls.add(call);
    if (throws) throw Exception('$name exploded');
    if (hangs) await Completer<void>().future;
    return value;
  }

  @override
  Future<bool> isAvailable(String locale) => _answer('available', can);
  @override
  Future<bool> canSpeak(SpeechRequest r) => _answer('can', can);
  @override
  Future<bool> speak(SpeechRequest r) => _answer('speak', plays);
  @override
  Future<void> prime(SpeechRequest r) async => calls.add('prime');
  @override
  Future<void> stop() async => calls.add('stop');
  @override
  Future<void> dispose() async {}
}

/// Records what would have played.
class FakePlayer implements ClipPlayer {
  final List<String> played = [];
  @override
  Future<void> playAsset(String asset, {double speed = 1.0}) async => played.add('asset:$asset');
  @override
  Future<void> playFile(String path, {double speed = 1.0}) async => played.add('file:$path');
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

/// Fake HTTP: answers every request with [respond]; counts calls.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.respond);
  final FutureOr<ResponseBody> Function(RequestOptions o, Map<String, dynamic> body) respond;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    final raw = requestStream == null ? '' : utf8.decode(await requestStream.expand((c) => c).toList());
    final body = raw.isEmpty ? <String, dynamic>{} : jsonDecode(raw) as Map<String, dynamic>;
    return respond(options, body);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(Object data, [int status = 200]) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

Dio fakeDio(FakeAdapter a) => Dio()..httpClientAdapter = a;

final wav = utf8.encode('RIFF....WAVEfake');
final wavB64 = base64Encode(wav);

const req = SpeechRequest(text: 'നമസ്കാരം', locale: 'ml-IN', clipPath: 'ml/0001.mp3');

AudioResolver build({
  AudioService? cached,
  AudioService? device,
  AudioService? sarvam,
  AudioService? bhashini,
  AudioEngine engine = AudioEngine.auto,
}) => AudioResolver(
  cached: cached ?? FakeAudio('cached', can: false),
  device: device ?? FakeAudio('device', can: false),
  sarvam: sarvam ?? FakeAudio('sarvam', can: false),
  bhashini: bhashini ?? FakeAudio('bhashini', can: false),
  engine: engine,
  timeout: const Duration(milliseconds: 200),
  probeTimeout: const Duration(milliseconds: 100),
);

void main() {
  group('resolver fallback order', () {
    test('auto prefers the cached clip when it exists', () async {
      final cached = FakeAudio('cached');
      final device = FakeAudio('device');
      final r = build(cached: cached, device: device);
      expect(await r.speak(req), isTrue);
      expect(r.lastUsed, 'cached');
      expect(device.calls, isEmpty);
    });

    test('auto tries cached → device → sarvam → bhashini, in that order', () async {
      final order = <String>[];
      FakeAudio track(String n, {bool can = false}) => _Tracked(n, order, can: can);
      final r = build(
        cached: track('cached'),
        device: track('device'),
        sarvam: track('sarvam'),
        bhashini: track('bhashini', can: true),
      );
      expect(await r.speak(req), isTrue);
      expect(order, ['cached', 'device', 'sarvam', 'bhashini']);
      expect(r.lastUsed, 'bhashini');
    });

    test('each layer wins over everything after it', () async {
      final r1 = build(sarvam: FakeAudio('sarvam'), bhashini: FakeAudio('bhashini'));
      expect(await r1.speak(req), isTrue);
      expect(r1.lastUsed, 'sarvam');

      final online = FakeAudio('sarvam');
      final r2 = build(device: FakeAudio('device'), sarvam: online);
      expect(await r2.speak(req), isTrue);
      expect(r2.lastUsed, 'device');
      expect(online.calls, isEmpty, reason: 'device TTS beats the network');
    });

    test('when every layer fails it is silent: false, no throw', () async {
      final r = build(
        cached: FakeAudio('cached', throws: true),
        device: FakeAudio('device', plays: false),
        sarvam: FakeAudio('sarvam', can: false),
        bhashini: FakeAudio('bhashini', hangs: true),
      );
      expect(await r.speak(req), isFalse);
      expect(r.lastUsed, isNull);
      expect(await build().canSpeak(req), isFalse);
      expect(await build().isAvailable('ml-IN'), isFalse);
    });

    test('a backend that throws is skipped, never surfaced', () async {
      final r = build(cached: FakeAudio('cached', throws: true), device: FakeAudio('device'));
      expect(await r.speak(req), isTrue);
      expect(r.lastUsed, 'device');
    });

    test('a backend that says yes but fails to play falls through', () async {
      final r = build(cached: FakeAudio('cached', plays: false), device: FakeAudio('device'));
      expect(await r.speak(req), isTrue);
      expect(r.lastUsed, 'device');
    });

    test('a hanging backend times out fast and falls through', () async {
      final slow = _SlowSpeak('sarvam');
      final r = build(sarvam: slow, bhashini: FakeAudio('bhashini'));
      final sw = Stopwatch()..start();
      expect(await r.speak(req), isTrue);
      expect(r.lastUsed, 'bhashini');
      expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
      expect(slow.calls, contains('stop'), reason: 'a timed-out engine is told to stop');
    });

    test('offlineOnly never touches online engines', () async {
      final sarvam = FakeAudio('sarvam');
      final bhashini = FakeAudio('bhashini');
      final r = build(sarvam: sarvam, bhashini: bhashini, engine: AudioEngine.offlineOnly);
      expect(await r.speak(req), isFalse);
      expect(await r.isAvailable('ml-IN'), isFalse);
      expect(sarvam.calls, isEmpty);
      expect(bhashini.calls, isEmpty);
    });

    test('sarvam engine tries cached first, then Sarvam, then device', () async {
      final r = build(sarvam: FakeAudio('sarvam'), device: FakeAudio('device'), engine: AudioEngine.sarvam);
      expect(await r.speak(req), isTrue);
      expect(r.lastUsed, 'sarvam');
      final r2 = build(device: FakeAudio('device'), engine: AudioEngine.bhashini);
      expect(await r2.speak(req), isTrue);
      expect(r2.lastUsed, 'device');
    });

    test('OFF is silent and calls nothing', () async {
      final cached = FakeAudio('cached');
      final device = FakeAudio('device');
      final r = build(cached: cached, device: device, engine: AudioEngine.off);
      expect(r.enabled, isFalse);
      expect(await r.speak(req), isFalse);
      expect(await r.isAvailable('ml-IN'), isFalse);
      await r.prime(req);
      expect(cached.calls, isEmpty);
      expect(device.calls, isEmpty);
    });

    test('prime warms only the backend that would play', () async {
      final device = FakeAudio('device');
      final sarvam = FakeAudio('sarvam');
      await build(device: device, sarvam: sarvam).prime(req);
      expect(device.calls, ['can', 'prime']);
      expect(sarvam.calls, isEmpty, reason: 'no API call when on-device TTS will speak');

      final sarvam2 = FakeAudio('sarvam');
      await build(sarvam: sarvam2).prime(req);
      expect(sarvam2.calls, ['can', 'prime']);
    });

    test('SilentAudio is a harmless no-op', () async {
      const s = SilentAudio();
      expect(await s.isAvailable('ml-IN'), isFalse);
      expect(await s.canSpeak(req), isFalse);
      expect(await s.speak(req), isFalse);
      await s.prime(req);
    });
  });

  group('providers', () {
    ProviderContainer container({required bool voiceOn, AudioService? device}) {
      final repo = InMemoryLearningRepository(
        settings: {'s.onboarded': 'true', 's.voice': '$voiceOn', 's.engine': AudioEngine.auto.name},
      );
      final c = ProviderContainer(
        overrides: [
          learningRepositoryProvider.overrideWithValue(repo),
          audioEnginesProvider.overrideWithValue(build(device: device ?? FakeAudio('device'))),
          activePackProvider.overrideWith(
            (ref) async => const LanguagePack(
              meta: PackMeta(
                id: 't',
                name: 'T',
                targetLang: 'ml',
                script: 'Malayalam',
                baseLangs: ['en'],
                version: '1',
                cardCount: 0,
              ),
              cards: [],
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    Future<bool> available(ProviderContainer c) async {
      c.listen(audioAvailableProvider, (_, _) {});
      await c.read(audioProbeProvider.future);
      return c.read(audioAvailableProvider);
    }

    test('master OFF → resolver is silent and audioAvailable is false', () async {
      final device = FakeAudio('device');
      final c = container(voiceOn: false, device: device);
      expect(c.read(audioServiceProvider).engine, AudioEngine.off);
      expect(await available(c), isFalse);
      expect(await c.read(audioServiceProvider).speak(req), isFalse);
      expect(device.calls, isEmpty, reason: 'nothing is even probed while voice is off');
    });

    test('voice on + a usable engine → available; switching OFF swaps live', () async {
      final c = container(voiceOn: true);
      expect(await available(c), isTrue);
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(voiceOn: false));
      expect(c.read(audioServiceProvider).engine, AudioEngine.off);
      expect(c.read(audioAvailableProvider), isFalse);
      // Turning it back on remembers the engine choice.
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(voiceOn: true, engine: AudioEngine.sarvam));
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(voiceOn: false));
      await c.read(settingsProvider.notifier).update((s) => s.copyWith(voiceOn: true));
      expect(c.read(audioServiceProvider).engine, AudioEngine.sarvam);
    });

    test('voice on but no engine usable (no keys, no TTS voice) → not available', () async {
      final c = container(voiceOn: true, device: FakeAudio('device', can: false));
      expect(await available(c), isFalse);
    });
  });

  group('engines', () {
    late Directory tmp;
    late AudioDiskCache cache;
    late FakePlayer player;
    const online = FixedNetworkStatus(online: true);
    const offline = FixedNetworkStatus(online: false);

    setUp(() {
      tmp = Directory.systemTemp.createTempSync('mozhi_audio_');
      cache = AudioDiskCache(root: () async => Directory('${tmp.path}/cache'));
      player = FakePlayer();
    });
    tearDown(() => tmp.deleteSync(recursive: true));

    SarvamAudio sarvam(FakeAdapter a, {String key = 'test-key', NetworkStatus network = online}) => SarvamAudio(
      config: SarvamConfig(apiKey: key),
      cache: cache,
      player: player,
      network: network,
      dio: fakeDio(a),
      fetchTimeout: const Duration(milliseconds: 300),
    );

    test('Sarvam: request shape per CLAUDE.md, defaults bulbul:v2 / anushka', () async {
      final adapter = FakeAdapter(
        (o, body) => jsonBody({
          'audios': [wavB64],
        }),
      );
      final s = sarvam(adapter);
      expect(await s.speak(req), isTrue);
      final o = adapter.requests.single;
      expect(o.uri.toString(), 'https://api.sarvam.ai/text-to-speech');
      expect(o.method, 'POST');
      expect(o.headers['api-subscription-key'], 'test-key');
      expect(o.data, {'text': 'നമസ്കാരം', 'target_language_code': 'ml-IN', 'speaker': 'anushka', 'model': 'bulbul:v2'});
      expect(player.played.single, startsWith('file:'));
      expect(File(player.played.single.substring(5)).readAsBytesSync(), wav);
    });

    test('Sarvam caches to disk: the second play makes no request', () async {
      final adapter = FakeAdapter(
        (o, body) => jsonBody({
          'audios': [wavB64],
        }),
      );
      final s = sarvam(adapter);
      expect(await s.speak(req), isTrue);
      expect(await s.speak(req), isTrue);
      expect(adapter.requests, hasLength(1));
      // Cached clips play even offline.
      final offlineSarvam = sarvam(adapter, network: offline);
      expect(await offlineSarvam.canSpeak(req), isTrue);
      expect(adapter.requests, hasLength(1));
    });

    test('cache key = hash of text + lang + speaker + model', () {
      String k(String text, String locale, String voice) =>
          AudioDiskCache.keyFor(text: text, locale: locale, voice: voice);
      final base = k('നമസ്കാരം', 'ml-IN', 'sarvam/bulbul:v2/anushka');
      expect(k('നമസ്കാരം', 'ml-IN', 'sarvam/bulbul:v2/anushka'), base);
      expect(k('നന്ദി', 'ml-IN', 'sarvam/bulbul:v2/anushka'), isNot(base));
      expect(k('നമസ്കാരം', 'hi-IN', 'sarvam/bulbul:v2/anushka'), isNot(base));
      expect(k('നമസ്കാരം', 'ml-IN', 'sarvam/bulbul:v2/abhilash'), isNot(base));
      expect(k('നമസ്കാരം', 'ml-IN', 'sarvam/bulbul:v3/anushka'), isNot(base));
      const custom = SarvamConfig(apiKey: 'k', model: 'bulbul:v3', speaker: 'meera');
      final s = SarvamAudio(config: custom, cache: cache, player: player, network: online);
      expect(s.voiceId, 'sarvam/bulbul:v3/meera');
    });

    test('CachedClipAudio replays a clip Sarvam fetched earlier, offline, with no request', () async {
      final adapter = FakeAdapter(
        (o, body) => jsonBody({
          'audios': [wavB64],
        }),
      );
      final s = sarvam(adapter);
      await s.prime(req);
      expect(adapter.requests, hasLength(1));
      expect(player.played, isEmpty, reason: 'prime never plays');

      final clips = CachedClipAudio(player: player, cache: cache, voices: [s.voiceId], bundle: _EmptyBundle());
      expect(await clips.isAvailable('ml-IN'), isTrue);
      expect(await clips.canSpeak(req), isTrue);
      expect(await clips.speak(req), isTrue);
      expect(player.played.single, startsWith('file:'));
      expect(adapter.requests, hasLength(1));

      await cache.clear();
      expect(await clips.canSpeak(req), isFalse);
      expect(await cache.sizeBytes(), 0);
    });

    test('missing key → Sarvam unavailable, no request; resolver falls through', () async {
      final adapter = FakeAdapter(
        (o, body) => jsonBody({
          'audios': [wavB64],
        }),
      );
      final s = sarvam(adapter, key: '');
      expect(s.configured, isFalse);
      expect(await s.isAvailable('ml-IN'), isFalse);
      expect(await s.canSpeak(req), isFalse);
      final r = build(sarvam: s, bhashini: FakeAudio('bhashini'));
      expect(await r.speak(req), isTrue);
      expect(r.lastUsed, 'bhashini');
      expect(adapter.requests, isEmpty);
    });

    test('env defaults: no keys are baked into the build', () {
      final env = SarvamConfig.fromEnvironment();
      expect(env.apiKey, isEmpty);
      expect(env.model, 'bulbul:v2');
      expect(env.speaker, 'anushka');
      expect(env.configured, isFalse);
      expect(BhashiniConfig.fromEnvironment().configured, isFalse);
    });

    test('no network → online engines skip instantly without a request', () async {
      final adapter = FakeAdapter(
        (o, body) => jsonBody({
          'audios': [wavB64],
        }),
      );
      final s = sarvam(adapter, network: offline);
      expect(await s.isAvailable('ml-IN'), isFalse);
      expect(await s.canSpeak(req), isFalse);
      expect(adapter.requests, isEmpty);
    });

    test('HTTP error / bad payload / slow server → false, never throws', () async {
      final err = sarvam(FakeAdapter((o, body) => jsonBody({'error': 'nope'}, 403)));
      expect(await err.speak(req), isFalse);
      final bad = sarvam(FakeAdapter((o, body) => jsonBody({'audios': []})));
      expect(await bad.speak(req), isFalse);
      final slow = sarvam(
        FakeAdapter((o, body) async {
          await Future<void>.delayed(const Duration(seconds: 3));
          return jsonBody({
            'audios': [wavB64],
          });
        }),
      );
      final sw = Stopwatch()..start();
      expect(await slow.speak(req), isFalse);
      expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
      expect(player.played, isEmpty);
    });

    test('Bhashini: without keys it reports unavailable', () async {
      final adapter = FakeAdapter((o, body) => jsonBody({}));
      final b = BhashiniAudio(
        config: const BhashiniConfig(),
        cache: cache,
        player: player,
        network: online,
        dio: fakeDio(adapter),
      );
      expect(await b.isAvailable('ml-IN'), isFalse);
      expect(await b.canSpeak(req), isFalse);
      expect(adapter.requests, isEmpty);
    });

    test('Bhashini: ULCA pipeline lookup, then compute, then cache', () async {
      final adapter = FakeAdapter((o, body) {
        if (o.uri.toString() == BhashiniConfig.defaultConfigEndpoint) {
          expect(o.headers['userID'], 'u1');
          expect(o.headers['ulcaApiKey'], 'k1');
          return jsonBody({
            'pipelineResponseConfig': [
              {
                'config': [
                  {'serviceId': 'svc-ml'},
                ],
              },
            ],
            'pipelineInferenceAPIEndPoint': {
              'callbackUrl': 'https://compute.example/infer',
              'inferenceApiKey': {'name': 'Authorization', 'value': 'inf-key'},
            },
          });
        }
        expect(o.uri.toString(), 'https://compute.example/infer');
        expect(o.headers['Authorization'], 'inf-key');
        final task = (body['pipelineTasks'] as List).single as Map;
        expect(task['taskType'], 'tts');
        expect((task['config'] as Map)['serviceId'], 'svc-ml');
        expect(((task['config'] as Map)['language'] as Map)['sourceLanguage'], 'ml');
        return jsonBody({
          'pipelineResponse': [
            {
              'audio': [
                {'audioContent': wavB64},
              ],
            },
          ],
        });
      });
      final b = BhashiniAudio(
        config: const BhashiniConfig(userId: 'u1', ulcaApiKey: 'k1'),
        cache: cache,
        player: player,
        network: online,
        dio: fakeDio(adapter),
      );
      expect(await b.isAvailable('ml-IN'), isTrue);
      expect(await b.speak(req), isTrue);
      expect(await b.speak(req), isTrue);
      expect(adapter.requests, hasLength(2), reason: 'one lookup + one compute; the replay is cached');
    });

    test('full chain with real engines, no keys, offline → silent', () async {
      final adapter = FakeAdapter((o, body) => jsonBody({}));
      final r = AudioResolver(
        cached: CachedClipAudio(player: player, cache: cache, bundle: _EmptyBundle()),
        device: FakeAudio('device-tts', can: false),
        sarvam: sarvam(adapter, key: '', network: offline),
        bhashini: BhashiniAudio(
          config: const BhashiniConfig(),
          cache: cache,
          player: player,
          network: offline,
          dio: fakeDio(adapter),
        ),
      );
      expect(await r.isAvailable('ml-IN'), isFalse);
      expect(await r.speak(req), isFalse);
      expect(adapter.requests, isEmpty);
      expect(player.played, isEmpty);
    });
  });
}

class _Tracked extends FakeAudio {
  _Tracked(super.name, this.order, {super.can});
  final List<String> order;
  @override
  Future<bool> canSpeak(SpeechRequest r) {
    order.add(name);
    return super.canSpeak(r);
  }
}

/// Speaks only after a long delay (a slow network).
class _SlowSpeak extends FakeAudio {
  _SlowSpeak(super.name);
  @override
  Future<bool> speak(SpeechRequest r) async {
    calls.add('speak');
    await Future<void>.delayed(const Duration(seconds: 5));
    return true;
  }
}

/// No bundled assets at all.
class _EmptyBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      return const StandardMessageCodec().encodeMessage(<String, Object>{})!;
    }
    throw FlutterError('no asset $key');
  }
}
