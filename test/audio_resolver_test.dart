import 'package:flutter_test/flutter_test.dart';
import 'package:mozhi/core/services/audio/audio_service.dart';

/// Test double: configurable availability / success / failure.
class FakeAudio implements AudioService {
  FakeAudio(this.name, {this.can = true, this.plays = true, this.throws = false});

  @override
  final String name;
  final bool can;
  final bool plays;
  final bool throws;
  final List<String> calls = [];

  @override
  Future<bool> canSpeak(SpeechRequest r) async {
    calls.add('can');
    if (throws) throw Exception('$name exploded');
    return can;
  }

  @override
  Future<bool> speak(SpeechRequest r) async {
    calls.add('speak');
    if (throws) throw Exception('$name exploded');
    return plays;
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

const req = SpeechRequest(text: 'നമസ്കാരം', locale: 'ml-IN', clipPath: 'ml/0001.mp3');

AudioResolver build({
  FakeAudio? cached,
  FakeAudio? device,
  FakeAudio? sarvam,
  FakeAudio? bhashini,
  AudioEngine engine = AudioEngine.auto,
}) =>
    AudioResolver(
      cached: cached ?? FakeAudio('cached', can: false),
      device: device ?? FakeAudio('device', can: false),
      sarvam: sarvam ?? FakeAudio('sarvam', can: false),
      bhashini: bhashini ?? FakeAudio('bhashini', can: false),
      engine: engine,
      timeout: const Duration(milliseconds: 200),
    );

void main() {
  test('auto prefers the cached clip when it exists', () async {
    final cached = FakeAudio('cached');
    final device = FakeAudio('device');
    final r = build(cached: cached, device: device);
    expect(await r.speak(req), isTrue);
    expect(r.lastUsed, 'cached');
    expect(device.calls, isEmpty);
  });

  test('auto falls back cached → device → sarvam → bhashini', () async {
    final r = build(bhashini: FakeAudio('bhashini'));
    expect(await r.speak(req), isTrue);
    expect(r.lastUsed, 'bhashini');

    final r2 = build(sarvam: FakeAudio('sarvam'), bhashini: FakeAudio('bhashini'));
    expect(await r2.speak(req), isTrue);
    expect(r2.lastUsed, 'sarvam');

    final r3 = build(device: FakeAudio('device'), sarvam: FakeAudio('sarvam'));
    expect(await r3.speak(req), isTrue);
    expect(r3.lastUsed, 'device');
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

  test('offlineOnly never touches online engines', () async {
    final sarvam = FakeAudio('sarvam');
    final r = build(sarvam: sarvam, engine: AudioEngine.offlineOnly);
    expect(await r.speak(req), isFalse);
    expect(sarvam.calls, isEmpty);
  });

  test('sarvam engine tries cached first, then Sarvam, then device', () async {
    final r = build(sarvam: FakeAudio('sarvam'), device: FakeAudio('device'), engine: AudioEngine.sarvam);
    expect(await r.speak(req), isTrue);
    expect(r.lastUsed, 'sarvam');
  });

  test('OFF is silent and calls nothing', () async {
    final cached = FakeAudio('cached');
    final r = build(cached: cached, engine: AudioEngine.off);
    expect(r.enabled, isFalse);
    expect(await r.speak(req), isFalse);
    expect(cached.calls, isEmpty);
  });

  test('when nothing can play it returns false quietly', () async {
    final r = build();
    expect(await r.speak(req), isFalse);
    expect(await r.canSpeak(req), isFalse);
  });

  test('SilentAudio is a harmless no-op', () async {
    const s = SilentAudio();
    expect(await s.canSpeak(req), isFalse);
    expect(await s.speak(req), isFalse);
  });
}
