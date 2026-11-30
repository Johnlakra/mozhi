import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/services/audio/audio_service.dart' show AudioEngine;
import '../../core/services/speech/pronunciation_scorer.dart';
import '../../core/services/speech/speech_factory.dart';
import '../../core/services/speech/speech_service.dart';

// Speech recognition lives entirely inside the Speak feature: nothing in
// home / learn / grow / data imports this file (voice is optional).

/// The recogniser set. Tests override this with fakes; the app gets Sarvam
/// (online) → on-device. Constructing it touches no plugin or network.
final speechEnginesProvider = Provider<SpeechResolver>((ref) {
  final resolver = createSpeechResolver(engine: AudioEngine.off);
  ref.onDispose(resolver.dispose);
  return resolver;
});

/// The resolver, following the voice engine picker + master switch.
final speechServiceProvider = Provider<SpeechResolver>((ref) {
  final resolver = ref.watch(speechEnginesProvider);
  resolver.engine = ref.watch(activeAudioEngineProvider);
  return resolver;
});

final scorerProvider = Provider((_) => const PronunciationScorer());

/// Background check: could the 🎤 be offered? Never prompts, never throws.
final speechProbeProvider = FutureProvider<bool>((ref) async {
  if (ref.watch(activeAudioEngineProvider) == AudioEngine.off) return false;
  final resolver = ref.watch(speechServiceProvider);
  ref.watch(audioNetworkChangesProvider);
  final locale = ref.watch(activePackProvider.select((p) => p.valueOrNull?.meta.ttsLocale)) ?? 'ml-IN';
  return resolver.isAvailable(locale);
});

/// Whether to show the 🎤. False with voice off, while probing, or with no
/// usable recogniser — the screen then offers self-rating only.
final speechAvailableProvider = Provider<bool>((ref) {
  if (!ref.watch(voiceEnabledProvider)) return false;
  return ref.watch(speechProbeProvider).valueOrNull ?? false;
});

/// A phrase the learner may say.
@immutable
class SpeechTarget {
  const SpeechTarget(this.ml, [this.roman]);
  final String ml;
  final String? roman;
}

enum AttemptPhase { idle, starting, listening, thinking, scored, fallback }

@immutable
class SpeechAttemptState {
  const SpeechAttemptState({
    this.phase = AttemptPhase.idle,
    this.levels = const [],
    this.result,
    this.bestIndex = 0,
    this.failure,
  });

  final AttemptPhase phase;

  /// Recent input levels (0..1), newest last — drives the waveform.
  final List<double> levels;

  /// Best-matching target's score (when [phase] is scored).
  final ScoreResult? result;
  final int bestIndex;

  /// Why we fell back to self-rating (when [phase] is fallback).
  final SpeechFailure? failure;

  bool get busy => phase == AttemptPhase.starting || phase == AttemptPhase.thinking;

  /// Friendly, non-blocking line for a fallback. Never an error wall.
  String? get fallbackMessage => switch (failure) {
    null => null,
    SpeechFailure.permissionDenied => "No problem — Kili won't use the mic. Say it aloud and tap 'I said it!'.",
    SpeechFailure.permissionBlocked => "Mic access is off for Mozhi (you can allow it in your phone's Settings). Say it aloud and tap 'I said it!' — it still counts.",
    SpeechFailure.nothingHeard => "Kili didn't catch that. Try once more, or tap 'I said it!'.",
    SpeechFailure.offline =>
      "Kili needs the internet to listen right now. Say it aloud and tap 'I said it!' — it still counts.",
    _ => "Kili can't listen right now. Say it aloud and tap 'I said it!' — it still counts.",
  };
}

/// One record → recognise → score attempt, keyed by where it's used
/// (`practice`, `roleplay:<id>`). Never throws; every problem ends in
/// [AttemptPhase.fallback] with a friendly message.
class SpeechAttemptNotifier extends AutoDisposeFamilyNotifier<SpeechAttemptState, String> {
  /// Recording stops by itself after this (a short phrase, not a speech).
  static const maxListen = Duration(seconds: 8);
  static const _levelHistory = 28;

  Timer? _autoStop;
  StreamSubscription<double>? _levelSub;
  List<SpeechTarget> _targets = const [];
  int _gen = 0;

  /// The resolver this attempt started (so dispose can stop it without
  /// reading providers).
  SpeechResolver? _speech;

  @override
  SpeechAttemptState build(String arg) {
    ref.onDispose(() {
      _gen++;
      _autoStop?.cancel();
      unawaited(_levelSub?.cancel());
      final speech = _speech;
      if (speech != null && speech.isListening) unawaited(speech.cancel());
    });
    return const SpeechAttemptState();
  }

  /// Mic tap: start, or stop and score.
  Future<void> toggle(List<SpeechTarget> targets, {required String locale}) async {
    if (state.phase == AttemptPhase.listening) return stop();
    if (state.busy) return;
    return start(targets, locale: locale);
  }

  Future<void> start(List<SpeechTarget> targets, {required String locale}) async {
    final gen = ++_gen;
    _targets = targets;
    state = const SpeechAttemptState(phase: AttemptPhase.starting);
    final speech = ref.read(speechServiceProvider);
    _speech = speech;
    final failure = await speech.start(locale);
    if (gen != _gen) return;
    if (failure != null) {
      _fallback(failure);
      return;
    }
    state = const SpeechAttemptState(phase: AttemptPhase.listening);
    unawaited(_levelSub?.cancel());
    _levelSub = speech.levels.listen((l) {
      if (state.phase != AttemptPhase.listening) return;
      final levels = [...state.levels, l];
      state = SpeechAttemptState(
        phase: AttemptPhase.listening,
        levels: levels.length > _levelHistory ? levels.sublist(levels.length - _levelHistory) : levels,
      );
    });
    _autoStop?.cancel();
    _autoStop = Timer(maxListen, () => unawaited(stop()));
  }

  Future<void> stop() async {
    if (state.phase != AttemptPhase.listening) return;
    final gen = ++_gen;
    _autoStop?.cancel();
    unawaited(_levelSub?.cancel());
    _levelSub = null;
    state = const SpeechAttemptState(phase: AttemptPhase.thinking);
    final SpeechResolver speech = _speech ?? ref.read(speechServiceProvider);
    final outcome = await speech.stop();
    if (gen != _gen) return;
    if (!outcome.ok) {
      _fallback(outcome.failure!);
      return;
    }
    final scorer = ref.read(scorerProvider);
    ScoreResult? best;
    var bestIndex = 0;
    for (var i = 0; i < _targets.length; i++) {
      final r = scorer.score(target: _targets[i].ml, roman: _targets[i].roman, transcript: outcome.transcript!);
      if (best == null || r.percent > best.percent) {
        best = r;
        bestIndex = i;
      }
    }
    if (best == null || !best.heard) {
      _fallback(SpeechFailure.nothingHeard);
      return;
    }
    state = SpeechAttemptState(phase: AttemptPhase.scored, result: best, bestIndex: bestIndex);
  }

  void _fallback(SpeechFailure failure) {
    state = SpeechAttemptState(phase: AttemptPhase.fallback, failure: failure);
    // e.g. the device turned out to have no Malayalam model: re-probe so the
    // 🎤 hides instead of failing again.
    if (failure == SpeechFailure.unavailable || failure == SpeechFailure.offline) {
      ref.invalidate(speechProbeProvider);
    }
  }

  /// Back to idle (new phrase / next turn), abandoning any recording.
  void reset() {
    _gen++;
    _autoStop?.cancel();
    unawaited(_levelSub?.cancel());
    _levelSub = null;
    if (state.phase == AttemptPhase.listening || state.phase == AttemptPhase.starting) {
      unawaited(_speech?.cancel());
    }
    if (state.phase != AttemptPhase.idle) state = const SpeechAttemptState();
  }
}

final speechAttemptProvider = NotifierProvider.autoDispose.family<SpeechAttemptNotifier, SpeechAttemptState, String>(
  SpeechAttemptNotifier.new,
);
