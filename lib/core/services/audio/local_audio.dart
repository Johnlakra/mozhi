import 'package:flutter/services.dart' show AssetBundle, AssetManifest, rootBundle;
import 'package:flutter_tts/flutter_tts.dart';

import 'audio_cache.dart';
import 'audio_service.dart';
import 'clip_player.dart';

/// Layer 1 — clips already on the device. Offline, instant, best quality:
/// * clips bundled with a pack (`assets/packs/<lang>/audio/*.mp3|wav`), and
/// * online clips fetched earlier by Sarvam / Bhashini (the [AudioDiskCache]).
class CachedClipAudio implements AudioService {
  CachedClipAudio({required this.player, this.cache, this.voices = const [], AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final ClipPlayer player;
  final AudioDiskCache? cache;

  /// Remote voice ids whose cached clips we may replay, in preference order.
  final List<String> voices;
  final AssetBundle _bundle;
  final Map<String, bool> _exists = {};
  bool? _bundledClips;

  @override
  String get name => 'cached-clip';

  @override
  Future<bool> isAvailable(String locale) async {
    if (await _hasBundledClips()) return true;
    return cache?.hasAnyFor(locale) ?? false;
  }

  @override
  Future<bool> canSpeak(SpeechRequest request) async {
    if (await _bundledAsset(request) != null) return true;
    return await _cachedFile(request) != null;
  }

  @override
  Future<bool> speak(SpeechRequest request) async {
    final speed = request.slow ? 0.7 : 1.0;
    final asset = await _bundledAsset(request);
    if (asset != null) {
      await player.playAsset(asset, speed: speed);
      return true;
    }
    final file = await _cachedFile(request);
    if (file == null) return false;
    await player.playFile(file, speed: speed);
    return true;
  }

  @override
  Future<void> prime(SpeechRequest request) async {}

  @override
  Future<void> stop() => player.stop();

  /// Owns the (shared) player: the resolver disposes this backend last-ish,
  /// and [JustAudioClipPlayer] tolerates use after dispose.
  @override
  Future<void> dispose() => player.dispose();

  Future<String?> _bundledAsset(SpeechRequest request) async {
    final path = request.clipPath;
    if (path == null || path.isEmpty) return null;
    final asset = path.startsWith('assets/') ? path : 'assets/packs/$path';
    final ok = _exists[asset] ??= await _assetExists(asset);
    return ok ? asset : null;
  }

  Future<String?> _cachedFile(SpeechRequest request) async {
    final cache = this.cache;
    if (cache == null || request.text.trim().isEmpty) return null;
    for (final voice in voices) {
      final key = AudioDiskCache.keyFor(text: request.text, locale: request.locale, voice: voice);
      final f = await cache.lookup(request.locale, key);
      if (f != null) return f.path;
    }
    return null;
  }

  Future<bool> _assetExists(String asset) async {
    try {
      await _bundle.load(asset);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _hasBundledClips() async {
    if (_bundledClips != null) return _bundledClips!;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
      return _bundledClips = manifest.listAssets().any(
        (a) => a.startsWith('assets/packs/') && a.contains('/audio/') && (a.endsWith('.mp3') || a.endsWith('.wav')),
      );
    } catch (_) {
      return _bundledClips = false;
    }
  }
}

/// Layer 2 — on-device text-to-speech (Android: Google TTS engine, iOS:
/// AVSpeechSynthesizer). Offline once the voice is installed. Malayalam
/// (ml-IN) quality varies by device, so cached clips are preferred; this is
/// also the voice for imported decks.
class DeviceTtsAudio implements AudioService {
  DeviceTtsAudio({FlutterTts? tts}) : _given = tts;

  final FlutterTts? _given;
  FlutterTts? _instance;

  /// Created lazily so nothing touches the TTS plugin while voice is off.
  FlutterTts get _tts => _instance ??= _given ?? FlutterTts();
  final Map<String, bool> _supported = {};

  @override
  String get name => 'device-tts';

  @override
  Future<bool> isAvailable(String locale) async => _supported[locale] ??= await _isSupported(locale);

  @override
  Future<bool> canSpeak(SpeechRequest request) async =>
      request.text.trim().isNotEmpty && await isAvailable(request.locale);

  Future<bool> _isSupported(String locale) async {
    try {
      final dynamic ok = await _tts.isLanguageAvailable(locale);
      return ok == true || ok == 1;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> speak(SpeechRequest request) async {
    await _tts.setLanguage(request.locale);
    await _tts.setSpeechRate(request.slow ? 0.3 : 0.45);
    await _tts.setPitch(1.0);
    await _tts.awaitSpeakCompletion(false);
    final dynamic r = await _tts.speak(request.text);
    return r == 1 || r == true;
  }

  @override
  Future<void> prime(SpeechRequest request) async {}

  @override
  Future<void> stop() async {
    await _instance?.stop();
  }

  @override
  Future<void> dispose() async {
    await _instance?.stop();
  }
}
