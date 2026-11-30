import 'dart:async';

import 'package:flutter/foundation.dart';

import '../audio/audio_service.dart' show AudioEngine;

/// Why a speaking attempt fell back to self-rating. None of these is an error
/// the learner needs to fix: the screen shows a friendly line and the
/// "I said it!" path, which still counts.
enum SpeechFailure {
  /// Voice is switched off (Settings → Voice & Audio).
  voiceOff,

  /// The learner said no to the mic (can ask again next tap).
  permissionDenied,

  /// Mic access is blocked at the OS level ("Don't ask again" / restricted).
  permissionBlocked,

  /// No microphone / the recorder couldn't start.
  noMic,

  /// No network for an online recogniser.
  offline,

  /// No recogniser for this language (no key, no on-device model).
  unavailable,

  /// Recording worked but nothing intelligible came back.
  nothingHeard,

  /// The recogniser was too slow.
  timeout,

  /// Anything else (bad response, plugin error).
  error,
}

/// Thrown by recognisers to report a specific [SpeechFailure]. The
/// [SpeechResolver] catches everything; nothing escapes to the UI.
class SpeechException implements Exception {
  const SpeechException(this.failure, [this.detail]);
  final SpeechFailure failure;
  final String? detail;
  @override
  String toString() => 'SpeechException(${failure.name}${detail == null ? '' : ': $detail'})';
}

/// The result of one attempt: a transcript, or why there isn't one.
@immutable
class SpeechOutcome {
  const SpeechOutcome.heard(String this.transcript, {required this.engine}) : failure = null;
  const SpeechOutcome.failed(SpeechFailure this.failure, {this.engine = ''}) : transcript = null;

  final String? transcript;
  final SpeechFailure? failure;

  /// Which recogniser produced it (for diagnostics).
  final String engine;

  bool get ok => transcript != null;

  @override
  String toString() => ok ? 'heard($engine: "$transcript")' : 'failed(${failure!.name})';
}

/// One speech-recognition backend (Sarvam online, on-device, ...).
///
/// Speaking is an optional layer (CLAUDE.md): only the Speak feature talks
/// to this, through [SpeechResolver]. Backends may throw or hang — the
/// resolver time-boxes every call and turns problems into a [SpeechOutcome].
abstract class SpeechRecognizer {
  String get name;

  /// Cheap check, **never** prompts for permission: could this backend
  /// recognise [locale] right now (key + network / platform support)?
  Future<bool> isAvailable(String locale);

  /// Starts capturing. Throws [SpeechException] (or anything) if it can't.
  Future<void> start(String locale);

  /// Input level, 0..1, while capturing (for the waveform).
  Stream<double> get levels;

  /// Stops capturing and returns what was said ('' if nothing).
  Future<String> finish();

  /// Stops capturing and throws the audio away.
  Future<void> cancel();

  Future<void> dispose();
}

/// Mic permission as the OS reports it.
enum MicPermission { granted, denied, blocked, unavailable }

/// Mic permission behind an interface so tests (and platforms without
/// permission_handler) can stand in.
abstract class MicAccess {
  /// Asks the OS — call **only** in response to the learner tapping 🎤.
  Future<MicPermission> request();
}

/// Always says yes / no — for tests and platforms with no permission model.
class FixedMicAccess implements MicAccess {
  const FixedMicAccess(this.answer);
  final MicPermission answer;
  @override
  Future<MicPermission> request() async => answer;
}

/// Picks a recogniser and runs one attempt at a time, gracefully.
///
/// Chain by engine setting (shared with the voice picker):
/// - `off`         → nothing (self-rate only)
/// - `offlineOnly` → on-device recogniser
/// - otherwise     → online (Sarvam) → on-device
///
/// Every method returns normally: failures come back as
/// [SpeechOutcome.failed] so the screen can fall back to self-rating.
class SpeechResolver {
  SpeechResolver({
    required this.mic,
    this.online,
    this.device,
    this.engine = AudioEngine.auto,
    this.probeTimeout = const Duration(seconds: 2),
    this.startTimeout = const Duration(seconds: 6),
    this.permissionTimeout = const Duration(seconds: 60),
    this.finishTimeout = const Duration(seconds: 12),
  });

  /// A resolver with no recognisers: the mic never shows.
  factory SpeechResolver.unavailable() => SpeechResolver(mic: const FixedMicAccess(MicPermission.unavailable));

  final MicAccess mic;
  final SpeechRecognizer? online;
  final SpeechRecognizer? device;
  AudioEngine engine;
  final Duration probeTimeout;
  final Duration startTimeout;
  final Duration permissionTimeout;
  final Duration finishTimeout;

  SpeechRecognizer? _active;
  final _levels = StreamController<double>.broadcast();
  StreamSubscription<double>? _levelSub;

  List<SpeechRecognizer> chainFor(AudioEngine e) => switch (e) {
    AudioEngine.off => const [],
    AudioEngine.offlineOnly => [?device],
    _ => [?online, ?device],
  };

  /// 0..1 input level of the current attempt.
  Stream<double> get levels => _levels.stream;

  bool get isListening => _active != null;

  /// Could the 🎤 be offered for [locale]? No permission prompt, never
  /// throws, each backend time-boxed.
  Future<bool> isAvailable(String locale) async {
    final chain = chainFor(engine);
    if (chain.isEmpty) return false;
    final answers = await Future.wait(chain.map((r) => _probe(r, locale)));
    return answers.any((a) => a);
  }

  Future<bool> _probe(SpeechRecognizer r, String locale) async {
    try {
      return await r.isAvailable(locale).timeout(probeTimeout);
    } catch (_) {
      return false;
    }
  }

  /// Asks for the mic (first tap only, on the OS's terms) and starts the
  /// first recogniser that can. Null on success, otherwise why not.
  Future<SpeechFailure?> start(String locale) async {
    await cancel();
    final chain = chainFor(engine);
    if (chain.isEmpty) return SpeechFailure.voiceOff;

    MicPermission permission;
    try {
      permission = await mic.request().timeout(permissionTimeout);
    } catch (_) {
      permission = MicPermission.unavailable;
    }
    switch (permission) {
      case MicPermission.granted:
        break;
      case MicPermission.denied:
        return SpeechFailure.permissionDenied;
      case MicPermission.blocked:
        return SpeechFailure.permissionBlocked;
      case MicPermission.unavailable:
        return SpeechFailure.noMic;
    }

    var reason = SpeechFailure.unavailable;
    for (final r in chain) {
      if (!await _probe(r, locale)) continue;
      // Listen first so levels emitted while starting aren't lost.
      unawaited(_levelSub?.cancel());
      _levelSub = r.levels.listen(_levels.add, onError: (Object _) {});
      try {
        await r.start(locale).timeout(startTimeout);
        _active = r;
        return null;
      } on SpeechException catch (e) {
        reason = e.failure;
        await _quietly(r.cancel);
      } on TimeoutException {
        reason = SpeechFailure.timeout;
        await _quietly(r.cancel);
      } catch (e) {
        debugPrint('[speech] ${r.name} could not start: ${e.runtimeType}');
        reason = SpeechFailure.noMic;
        await _quietly(r.cancel);
      }
    }
    unawaited(_levelSub?.cancel());
    _levelSub = null;
    return reason;
  }

  /// Stops the attempt and returns the transcript (or why there isn't one).
  Future<SpeechOutcome> stop() async {
    final r = _active;
    _active = null;
    unawaited(_levelSub?.cancel());
    _levelSub = null;
    if (r == null) return const SpeechOutcome.failed(SpeechFailure.nothingHeard);
    try {
      final text = (await r.finish().timeout(finishTimeout)).trim();
      if (text.isEmpty) return SpeechOutcome.failed(SpeechFailure.nothingHeard, engine: r.name);
      return SpeechOutcome.heard(text, engine: r.name);
    } on SpeechException catch (e) {
      return SpeechOutcome.failed(e.failure, engine: r.name);
    } on TimeoutException {
      await _quietly(r.cancel);
      return SpeechOutcome.failed(SpeechFailure.timeout, engine: r.name);
    } catch (e) {
      debugPrint('[speech] ${r.name} failed: ${e.runtimeType}');
      await _quietly(r.cancel);
      return SpeechOutcome.failed(SpeechFailure.error, engine: r.name);
    }
  }

  /// Abandons any attempt in progress.
  Future<void> cancel() async {
    final r = _active;
    _active = null;
    unawaited(_levelSub?.cancel());
    _levelSub = null;
    if (r != null) await _quietly(r.cancel);
  }

  Future<void> dispose() async {
    await cancel();
    for (final r in {?online, ?device}) {
      await _quietly(r.dispose);
    }
    await _levels.close();
  }

  static Future<void> _quietly(Future<void> Function() f) async {
    try {
      await f().timeout(const Duration(seconds: 2));
    } catch (_) {}
  }
}
