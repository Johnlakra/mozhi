import 'dart:async';

import 'package:flutter/foundation.dart';

import 'audio_cache.dart';

/// What to say. [clipPath] is a bundled asset clip, when the pack ships one.
@immutable
class SpeechRequest {
  const SpeechRequest({required this.text, required this.locale, this.clipPath, this.slow = false});

  final String text;

  /// e.g. "ml-IN".
  final String locale;
  final String? clipPath;
  final bool slow;

  String get cacheKey => '$locale|${slow ? 's' : 'n'}|$text';

  @override
  bool operator ==(Object other) =>
      other is SpeechRequest &&
      other.text == text &&
      other.locale == locale &&
      other.clipPath == clipPath &&
      other.slow == slow;

  @override
  int get hashCode => Object.hash(text, locale, clipPath, slow);
}

/// One pronunciation backend.
///
/// Voice is an optional layer (CLAUDE.md): core screens depend only on this
/// interface (through [AudioResolver]), never on a concrete engine. Backends
/// may throw or hang — the resolver guards every call with a timeout and
/// falls through — but well-behaved backends return false instead.
abstract class AudioService {
  String get name;

  /// Engine-level check: could this backend speak [locale] at all right now?
  /// (clips bundled / voice installed / key + network present). Used to decide
  /// whether to show 🔊 controls and serve listening exercises.
  Future<bool> isAvailable(String locale);

  /// Cheap per-request check: can this backend handle [request] right now?
  Future<bool> canSpeak(SpeechRequest request);

  /// Plays the request. Returns true if audio actually started playing.
  Future<bool> speak(SpeechRequest request);

  /// Warms caches for an upcoming card (e.g. fetches + stores an online clip)
  /// without playing anything. Best effort; a no-op for offline backends.
  Future<void> prime(SpeechRequest request);

  Future<void> stop();

  Future<void> dispose();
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
  Future<bool> isAvailable(String locale) async => false;
  @override
  Future<bool> canSpeak(SpeechRequest request) async => false;
  @override
  Future<bool> speak(SpeechRequest request) async => false;
  @override
  Future<void> prime(SpeechRequest request) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

/// The graceful fallback chain. This is the only AudioService the UI ever sees.
///
/// Rules:
/// * tries backends in order for the chosen [AudioEngine]
///   (auto: cached clip → device TTS → Sarvam → Bhashini);
/// * a backend that says it can't, times out, or throws is skipped;
/// * when nothing can play, it quietly returns false (effectively
///   [SilentAudio]) — never throws, never blocks the UI for long.
class AudioResolver implements AudioService {
  AudioResolver({
    required this.cached,
    required this.device,
    required this.sarvam,
    required this.bhashini,
    this.engine = AudioEngine.auto,
    this.timeout = const Duration(seconds: 6),
    this.probeTimeout = const Duration(seconds: 2),
    this.cache,
    Stream<void>? availabilityChanges,
  }) : _changes = availabilityChanges;

  final AudioService cached;
  final AudioService device;
  final AudioService sarvam;
  final AudioService bhashini;

  /// Active engine. Settings swaps this live; [AudioEngine.off] = silent.
  AudioEngine engine;

  /// Upper bound for one backend's [speak] (includes an online fetch).
  final Duration timeout;

  /// Upper bound for availability checks ([canSpeak] / [isAvailable]).
  final Duration probeTimeout;

  /// Disk cache of fetched online clips (for "Clear audio cache").
  final AudioDiskCache? cache;
  final Stream<void>? _changes;

  AudioService? _current;
  int _generation = 0;

  /// Last backend that actually played (for debugging / settings UI).
  String? lastUsed;

  @override
  String get name => 'resolver(${engine.name})';

  /// Fires when something that affects availability changes (connectivity).
  Stream<void> get availabilityChanges => _changes ?? const Stream<void>.empty();

  List<AudioService> get backends => [cached, device, sarvam, bhashini];

  List<AudioService> chainFor(AudioEngine e) => switch (e) {
    AudioEngine.auto => [cached, device, sarvam, bhashini],
    AudioEngine.offlineOnly => [cached, device],
    AudioEngine.sarvam => [cached, sarvam, device],
    AudioEngine.bhashini => [cached, bhashini, device],
    AudioEngine.off => const [],
  };

  List<AudioService> get chain => chainFor(engine);

  bool get enabled => engine != AudioEngine.off;

  @override
  Future<bool> isAvailable(String locale) => isAvailableWith(engine, locale);

  /// True when at least one backend in [e]'s chain could speak [locale].
  /// Backends are probed in parallel; answers as soon as one says yes, and
  /// within [probeTimeout] at worst.
  Future<bool> isAvailableWith(AudioEngine e, String locale) {
    final chain = chainFor(e);
    if (chain.isEmpty) return Future.value(false);
    final done = Completer<bool>();
    var pending = chain.length;
    for (final s in chain) {
      _safe(() => s.isAvailable(locale), false, probeTimeout).then((ok) {
        pending--;
        if (done.isCompleted) return;
        if (ok || pending == 0) done.complete(ok);
      });
    }
    return done.future;
  }

  /// Per-backend availability, for the Voice & Audio screen.
  Future<Map<String, bool>> status(String locale) async => {
    for (final s in backends) s.name: await _safe(() => s.isAvailable(locale), false, probeTimeout),
  };

  @override
  Future<bool> canSpeak(SpeechRequest request) async {
    for (final s in chain) {
      if (await _safe(() => s.canSpeak(request), false, probeTimeout)) return true;
    }
    return false;
  }

  /// Convenience form: `speakText('നമസ്കാരം', langCode: 'ml-IN')`.
  Future<bool> speakText(String text, {required String langCode, bool slow = false, String? clipPath}) =>
      speak(SpeechRequest(text: text, locale: langCode, clipPath: clipPath, slow: slow));

  @override
  Future<bool> speak(SpeechRequest request) async {
    if (!enabled || (request.text.trim().isEmpty && request.clipPath == null)) return false;
    await stop();
    final generation = ++_generation;
    for (final s in chain) {
      final can = await _safe(() => s.canSpeak(request), false, probeTimeout);
      if (generation != _generation) return false; // superseded by a newer tap
      if (!can) continue;
      _current = s;
      var timedOut = false;
      final played = await _safe(() => s.speak(request), false, timeout, onTimeout: () => timedOut = true);
      if (generation != _generation) return false;
      if (played) {
        lastUsed = s.name;
        return true;
      }
      if (timedOut) await _safe(s.stop, null, probeTimeout);
    }
    _current = null;
    return false;
  }

  /// Warms the first backend in the chain that can handle [request]. Offline
  /// backends make this a no-op; online ones fetch into the disk cache, so the
  /// clip later plays instantly (and offline). Never throws.
  @override
  Future<void> prime(SpeechRequest request) async {
    if (!enabled) return;
    for (final s in chain) {
      if (await _safe(() => s.canSpeak(request), false, probeTimeout)) {
        await _safe(() => s.prime(request), null, timeout);
        return;
      }
    }
  }

  @override
  Future<void> stop() async {
    final c = _current;
    if (c != null) await _safe(c.stop, null, probeTimeout);
  }

  /// Deletes fetched online clips. Bundled clips are untouched.
  Future<void> clearCache() async {
    final c = cache;
    if (c != null) await _safe(c.clear, null, timeout);
  }

  Future<int> cacheSizeBytes() async {
    final c = cache;
    return c == null ? 0 : _safe(c.sizeBytes, 0, timeout);
  }

  @override
  Future<void> dispose() async {
    for (final s in backends) {
      await _safe(s.dispose, null, probeTimeout);
    }
  }

  Future<T> _safe<T>(Future<T> Function() op, T fallback, Duration limit, {void Function()? onTimeout}) async {
    try {
      return await op().timeout(limit);
    } on TimeoutException {
      onTimeout?.call();
      debugPrint('[audio] timed out after $limit, falling through');
      return fallback;
    } catch (e) {
      debugPrint('[audio] fallback after error: $e');
      return fallback;
    }
  }
}
