import 'dart:async';

import 'package:flutter/foundation.dart';

/// What to say. [clipPath] is a bundled asset clip, when the pack ships one.
@immutable
class SpeechRequest {
  const SpeechRequest({
    required this.text,
    required this.locale,
    this.clipPath,
    this.slow = false,
  });

  final String text;

  /// e.g. "ml-IN".
  final String locale;
  final String? clipPath;
  final bool slow;

  String get cacheKey => '$locale|${slow ? 's' : 'n'}|$text';
}

/// One pronunciation backend. Implementations must never throw to callers of
/// [AudioResolver]; the resolver also guards them.
abstract class AudioService {
  String get name;

  /// Cheap check: can this backend handle the request right now?
  /// (clip exists / voice installed / key + network present)
  Future<bool> canSpeak(SpeechRequest request);

  /// Plays the request. Returns true if audio actually played.
  Future<bool> speak(SpeechRequest request);

  Future<void> stop();

  Future<void> dispose() async {}
}

/// User's choice in Settings → Voice & Audio.
enum AudioEngine {
  /// cached clip → on-device TTS → Sarvam → Bhashini
  auto,

  /// cached clip → on-device TTS. Never touches the network.
  offlineOnly,

  /// cached clip → Sarvam → on-device TTS
  sarvam,

  /// cached clip → Bhashini → on-device TTS
  bhashini,

  /// Voice features off. Everything core still works.
  off,
}

/// Plays nothing. The UI hides audio controls when this is active.
class SilentAudio implements AudioService {
  const SilentAudio();
  @override
  String get name => 'silent';
  @override
  Future<bool> canSpeak(SpeechRequest request) async => false;
  @override
  Future<bool> speak(SpeechRequest request) async => false;
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

/// The graceful fallback chain. This is the only AudioService the UI ever sees.
///
/// Rules:
/// * tries backends in order for the chosen [AudioEngine];
/// * a backend that says it can't, times out, or throws is skipped;
/// * when nothing can play, it quietly returns false — never throws, never blocks.
class AudioResolver implements AudioService {
  AudioResolver({
    required this.cached,
    required this.device,
    required this.sarvam,
    required this.bhashini,
    this.engine = AudioEngine.auto,
    this.timeout = const Duration(seconds: 6),
  });

  final AudioService cached;
  final AudioService device;
  final AudioService sarvam;
  final AudioService bhashini;
  AudioEngine engine;
  final Duration timeout;

  AudioService? _current;

  /// Last backend that actually played (for debugging / settings UI).
  String? lastUsed;

  @override
  String get name => 'resolver(${engine.name})';

  List<AudioService> get chain => switch (engine) {
        AudioEngine.auto => [cached, device, sarvam, bhashini],
        AudioEngine.offlineOnly => [cached, device],
        AudioEngine.sarvam => [cached, sarvam, device],
        AudioEngine.bhashini => [cached, bhashini, device],
        AudioEngine.off => const [],
      };

  bool get enabled => engine != AudioEngine.off;

  @override
  Future<bool> canSpeak(SpeechRequest request) async {
    for (final s in chain) {
      if (await _safe(() => s.canSpeak(request), false)) return true;
    }
    return false;
  }

  @override
  Future<bool> speak(SpeechRequest request) async {
    if (!enabled) return false;
    await stop();
    for (final s in chain) {
      final can = await _safe(() => s.canSpeak(request), false);
      if (!can) continue;
      _current = s;
      final played = await _safe(() => s.speak(request), false);
      if (played) {
        lastUsed = s.name;
        return true;
      }
    }
    _current = null;
    return false;
  }

  @override
  Future<void> stop() async {
    final c = _current;
    if (c != null) await _safe(c.stop, null);
  }

  @override
  Future<void> dispose() async {
    for (final s in [cached, device, sarvam, bhashini]) {
      await _safe(s.dispose, null);
    }
  }

  Future<T> _safe<T>(Future<T> Function() op, T fallback) async {
    try {
      return await op().timeout(timeout);
    } catch (e) {
      debugPrint('[audio] fallback after error: $e');
      return fallback;
    }
  }
}
