// Speech recognition: the resolver's graceful fallbacks and the Sarvam STT
// request, against fakes — no mic, no plugins, no real network.
import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/core/services/audio/audio_service.dart' show AudioEngine;
import 'package:mozhi/core/services/audio/network_status.dart';
import 'package:mozhi/core/services/speech/sarvam_stt.dart';
import 'package:mozhi/core/services/speech/speech_service.dart';

import '../helpers/fake_speech.dart';

/// Fake HTTP: hands the raw (multipart) body to [respond].
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.respond);
  final FutureOr<ResponseBody> Function(RequestOptions o, String body) respond;
  final List<RequestOptions> requests = [];
  final List<String> bodies = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancel) async {
    requests.add(options);
    final raw = requestStream == null
        ? ''
        : utf8.decode(await requestStream.expand((c) => c).toList(), allowMalformed: true);
    bodies.add(raw);
    return respond(options, raw);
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

const online = FixedNetworkStatus(online: true);
const offline = FixedNetworkStatus(online: false);
final wav = utf8.encode('RIFF${'x' * 120}WAVEfake-pcm');

void main() {
  group('SpeechResolver', () {
    SpeechResolver build({
      MicAccess mic = const FixedMicAccess(MicPermission.granted),
      SpeechRecognizer? online,
      SpeechRecognizer? device,
      AudioEngine engine = AudioEngine.auto,
    }) => SpeechResolver(
      mic: mic,
      online: online,
      device: device,
      engine: engine,
      probeTimeout: const Duration(milliseconds: 100),
      startTimeout: const Duration(milliseconds: 200),
      finishTimeout: const Duration(milliseconds: 200),
    );

    test('voice off: unavailable, no permission prompt, no recogniser touched', () async {
      final mic = CountingMic(MicPermission.granted);
      final r = FakeRecognizer(say: () => 'x');
      final s = build(mic: mic, online: r, device: r, engine: AudioEngine.off);
      expect(await s.isAvailable('ml-IN'), isFalse);
      expect(await s.start('ml-IN'), SpeechFailure.voiceOff);
      expect(mic.requests, 0);
      expect(r.calls, isEmpty);
    });

    test('availability never prompts for the mic', () async {
      final mic = CountingMic(MicPermission.granted);
      final s = build(mic: mic, device: FakeRecognizer());
      expect(await s.isAvailable('ml-IN'), isTrue);
      expect(mic.requests, 0);
    });

    test('permission denied / blocked / no mic → failure, recogniser never started', () async {
      for (final (answer, failure) in [
        (MicPermission.denied, SpeechFailure.permissionDenied),
        (MicPermission.blocked, SpeechFailure.permissionBlocked),
        (MicPermission.unavailable, SpeechFailure.noMic),
      ]) {
        final r = FakeRecognizer(say: () => 'x');
        final s = build(mic: FixedMicAccess(answer), device: r);
        expect(await s.start('ml-IN'), failure);
        expect(r.calls.where((c) => c.startsWith('start')), isEmpty);
        expect((await s.stop()).ok, isFalse);
      }
    });

    test('auto: online first; falls through to on-device when online is unavailable', () async {
      final sarvam = FakeRecognizer(name: 'sarvam', available: false, say: () => 'online');
      final device = FakeRecognizer(name: 'device', say: () => 'ചായ');
      final s = build(online: sarvam, device: device);
      expect(await s.start('ml-IN'), isNull);
      final out = await s.stop();
      expect(out.ok, isTrue);
      expect(out.transcript, 'ചായ');
      expect(out.engine, 'device');
    });

    test('a recogniser that throws on start falls through to the next', () async {
      final sarvam = FakeRecognizer(name: 'sarvam', startThrows: Exception('boom'), say: () => 'no');
      final device = FakeRecognizer(name: 'device', say: () => 'yes');
      final s = build(online: sarvam, device: device);
      expect(await s.start('ml-IN'), isNull);
      expect((await s.stop()).transcript, 'yes');
      expect(sarvam.calls, contains('cancel'));
    });

    test('offline only never uses the online recogniser', () async {
      final sarvam = FakeRecognizer(name: 'sarvam', say: () => 'online');
      final s = build(online: sarvam, device: FakeRecognizer(available: false), engine: AudioEngine.offlineOnly);
      expect(await s.isAvailable('ml-IN'), isFalse);
      expect(await s.start('ml-IN'), SpeechFailure.unavailable);
      expect(sarvam.calls, isEmpty);
    });

    test('silence → nothingHeard; slow recogniser → timeout; never throws', () async {
      final quiet = build(device: FakeRecognizer(say: () => '   '));
      await quiet.start('ml-IN');
      expect((await quiet.stop()).failure, SpeechFailure.nothingHeard);

      final slow = build(device: FakeRecognizer(finishHangs: true));
      await slow.start('ml-IN');
      expect((await slow.stop()).failure, SpeechFailure.timeout);
    });

    test('levels stream through while listening', () async {
      final s = build(device: FakeRecognizer(say: () => 'x'));
      final seen = <double>[];
      final sub = s.levels.listen(seen.add);
      await s.start('ml-IN');
      await Future<void>.delayed(Duration.zero);
      expect(seen, isNotEmpty);
      await s.stop();
      await sub.cancel();
    });
  });

  group('Sarvam STT', () {
    SarvamSpeechRecognizer sarvam(
      FakeAdapter a, {
      String key = 'test-key',
      NetworkStatus network = online,
      FakeCapture? capture,
      String? endpoint,
    }) => SarvamSpeechRecognizer(
      config: SarvamSttConfig(apiKey: key, endpoint: endpoint ?? SarvamSttConfig.defaultEndpoint),
      capture: capture ?? FakeCapture(bytes: wav),
      network: network,
      dio: Dio()..httpClientAdapter = a,
      requestTimeout: const Duration(milliseconds: 300),
    );

    test('records, uploads multipart with key + model + language, returns the transcript', () async {
      final a = FakeAdapter((o, body) => jsonBody({'request_id': '1', 'transcript': 'ഒരു ചായ വേണം'}));
      final capture = FakeCapture(bytes: wav);
      final r = sarvam(a, capture: capture);
      expect(await r.isAvailable('ml-IN'), isTrue);
      await r.start('ml-IN');
      expect(await r.finish(), 'ഒരു ചായ വേണം');

      expect(capture.calls, ['start', 'stop']);
      expect(a.requests.single.uri.toString(), 'https://api.sarvam.ai/speech-to-text');
      expect(a.requests.single.method, 'POST');
      expect(a.requests.single.headers['api-subscription-key'], 'test-key');
      expect(a.requests.single.contentType, startsWith('multipart/form-data'));
      final body = a.bodies.single;
      expect(body, contains('name="file"; filename="speech.wav"'));
      expect(body, contains('name="model"'));
      expect(body, contains(SarvamSttConfig.defaultModel));
      expect(body, contains('name="language_code"'));
      expect(body, contains('ml-IN'));
      expect(body, contains('WAVEfake-pcm'));
    });

    test('no key → unavailable, and nothing is recorded or sent', () async {
      final a = FakeAdapter((o, b) => jsonBody({'transcript': 'x'}));
      final capture = FakeCapture(bytes: wav);
      final r = sarvam(a, key: '', capture: capture);
      expect(await r.isAvailable('ml-IN'), isFalse);
      await expectLater(
        r.start('ml-IN'),
        throwsA(isA<SpeechException>().having((e) => e.failure, 'failure', SpeechFailure.unavailable)),
      );
      expect(capture.calls, isEmpty);
      expect(a.requests, isEmpty);
    });

    test('a proxy endpoint works without a key on the device', () async {
      final a = FakeAdapter((o, b) => jsonBody({'transcript': 'നന്ദി'}));
      final r = sarvam(a, key: '', endpoint: 'https://proxy.example/stt');
      expect(await r.isAvailable('ml-IN'), isTrue);
      await r.start('ml-IN');
      expect(await r.finish(), 'നന്ദി');
      expect(a.requests.single.headers.containsKey('api-subscription-key'), isFalse);
    });

    test('offline → unavailable / offline, no request', () async {
      final a = FakeAdapter((o, b) => jsonBody({'transcript': 'x'}));
      final r = sarvam(a, network: offline);
      expect(await r.isAvailable('ml-IN'), isFalse);
      await expectLater(
        r.start('ml-IN'),
        throwsA(isA<SpeechException>().having((e) => e.failure, 'failure', SpeechFailure.offline)),
      );
      expect(a.requests, isEmpty);
    });

    test('unsupported language → unavailable', () async {
      final r = sarvam(FakeAdapter((o, b) => jsonBody({})));
      expect(await r.isAvailable('fr-FR'), isFalse);
    });

    test('HTTP error, bad payload and a slow server all become SpeechExceptions', () async {
      final errors = sarvam(FakeAdapter((o, b) => jsonBody({'error': 'nope'}, 500)));
      await errors.start('ml-IN');
      await expectLater(errors.finish(), throwsA(isA<SpeechException>()));

      final bad = sarvam(FakeAdapter((o, b) => jsonBody({'text': 'wrong field'})));
      await bad.start('ml-IN');
      await expectLater(bad.finish(), throwsA(isA<SpeechException>()));

      final slow = sarvam(
        FakeAdapter((o, b) async {
          await Future<void>.delayed(const Duration(seconds: 2));
          return jsonBody({'transcript': 'late'});
        }),
      );
      await slow.start('ml-IN');
      await expectLater(
        slow.finish(),
        throwsA(isA<SpeechException>().having((e) => e.failure, 'failure', SpeechFailure.timeout)),
      );
    });

    test('an empty recording is "nothing heard" without a request', () async {
      final a = FakeAdapter((o, b) => jsonBody({'transcript': 'x'}));
      final r = sarvam(a, capture: FakeCapture(bytes: [1, 2, 3]));
      await r.start('ml-IN');
      expect(await r.finish(), '');
      expect(a.requests, isEmpty);
    });

    test('through the resolver, a server error ends as a graceful outcome', () async {
      final s = SpeechResolver(
        mic: const FixedMicAccess(MicPermission.granted),
        online: sarvam(FakeAdapter((o, b) => jsonBody({}, 503))),
      );
      expect(await s.start('ml-IN'), isNull);
      final out = await s.stop();
      expect(out.ok, isFalse);
      expect(out.failure, SpeechFailure.error);
    });
  });
}
