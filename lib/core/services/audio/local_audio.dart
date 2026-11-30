import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

import 'audio_service.dart';

/// Plays clips bundled with a pack (`assets/packs/<pack>/audio/*.mp3|wav`).
/// Best quality, instant, fully offline.
class CachedClipAudio implements AudioService {
  CachedClipAudio({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  final Map<String, bool> _exists = {};

  @override
  String get name => 'cached-clip';

  @override
  Future<bool> canSpeak(SpeechRequest request) async {
    final path = request.clipPath;
    if (path == null || path.isEmpty) return false;
    final asset = _assetPath(path);
    return _exists[asset] ??= await _assetExists(asset);
  }

  @override
  Future<bool> speak(SpeechRequest request) async {
    final asset = _assetPath(request.clipPath!);
    await _player.setAsset(asset);
    await _player.setSpeed(request.slow ? 0.7 : 1.0);
    await _player.play();
    return true;
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();

  String _assetPath(String p) => p.startsWith('assets/') ? p : 'assets/packs/$p';

  Future<bool> _assetExists(String asset) async {
    try {
      await rootBundle.load(asset);
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// On-device text-to-speech (Android: Google TTS engine, iOS: AVSpeechSynthesizer).
/// Offline once the voice is installed. Malayalam (ml-IN) quality varies by device,
/// so cached clips are preferred for bundled packs.
class DeviceTtsAudio implements AudioService {
  DeviceTtsAudio({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  final Map<String, bool> _supported = {};

  @override
  String get name => 'device-tts';

  @override
  Future<bool> canSpeak(SpeechRequest request) async {
    return _supported[request.locale] ??= await _isSupported(request.locale);
  }

  Future<bool> _isSupported(String locale) async {
    final dynamic ok = await _tts.isLanguageAvailable(locale);
    return ok == true || ok == 1;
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
  Future<void> stop() async {
    await _tts.stop();
  }

  @override
  Future<void> dispose() async {
    await _tts.stop();
  }
}
