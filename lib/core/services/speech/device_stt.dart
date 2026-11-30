import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech_service.dart';

/// On-device recognition via `speech_to_text` (Android SpeechRecognizer /
/// iOS SFSpeechRecognizer). Works offline where the OS has the language;
/// many devices have no Malayalam model, in which case this reports
/// [SpeechFailure.unavailable] once and then hides itself.
///
/// The plugin is created lazily — its `initialize()` can prompt for
/// permission, so it only runs after the learner taps 🎤.
class DeviceSpeechRecognizer implements SpeechRecognizer {
  DeviceSpeechRecognizer({SpeechToText Function()? create, bool? platformSupported})
    : _create = create ?? SpeechToText.new,
      _platformSupported = platformSupported ?? (!kIsWeb && (Platform.isAndroid || Platform.isIOS));

  final SpeechToText Function() _create;
  final bool _platformSupported;
  SpeechToText? _stt;
  bool _initialized = false;

  /// Languages we learned the device can't recognise (session memory).
  final Set<String> _unsupported = {};
  final _levels = StreamController<double>.broadcast();
  String _words = '';
  Completer<void>? _final;

  @override
  String get name => 'device-stt';

  static String _lang(String locale) => locale.split(RegExp('[-_]')).first.toLowerCase();

  @override
  Future<bool> isAvailable(String locale) async => _platformSupported && !_unsupported.contains(_lang(locale));

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<void> start(String locale) async {
    if (!_platformSupported) throw const SpeechException(SpeechFailure.unavailable);
    final lang = _lang(locale);
    final stt = _stt ??= _create();
    if (!_initialized) {
      _initialized = await stt.initialize(onError: _onError, onStatus: _onStatus);
      if (!_initialized) {
        _unsupported.add(lang);
        throw const SpeechException(SpeechFailure.unavailable, 'speech recogniser not initialised');
      }
    }
    final locales = await stt.locales();
    final match = locales.where((l) => _lang(l.localeId) == lang).firstOrNull;
    if (match == null) {
      _unsupported.add(lang);
      throw SpeechException(SpeechFailure.unavailable, 'no on-device $lang');
    }
    _words = '';
    _final = Completer<void>();
    await stt.listen(
      onResult: _onResult,
      onSoundLevelChange: (level) => _levels.add(((level + 2) / 12).clamp(0.0, 1.0)),
      listenOptions: SpeechListenOptions(
        localeId: match.localeId,
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      ),
    );
  }

  void _onResult(SpeechRecognitionResult r) {
    _words = r.recognizedWords;
    if (r.finalResult && !(_final?.isCompleted ?? true)) _final!.complete();
  }

  void _onError(SpeechRecognitionError e) {
    debugPrint('[speech] device-stt: ${e.errorMsg}');
    if (!(_final?.isCompleted ?? true)) _final!.complete();
  }

  void _onStatus(String status) {
    if (status == SpeechToText.doneStatus && !(_final?.isCompleted ?? true)) _final!.complete();
  }

  @override
  Future<String> finish() async {
    final stt = _stt;
    if (stt == null) return '';
    if (stt.isListening) await stt.stop();
    // Wait briefly for the final result; partial words are fine otherwise.
    try {
      await (_final?.future ?? Future<void>.value()).timeout(const Duration(milliseconds: 2500));
    } on TimeoutException {
      // keep what we have
    }
    return _words;
  }

  @override
  Future<void> cancel() async {
    _words = '';
    if (!(_final?.isCompleted ?? true)) _final!.complete();
    final stt = _stt;
    if (stt != null && stt.isListening) await stt.cancel();
  }

  @override
  Future<void> dispose() async {
    await cancel();
    await _levels.close();
  }
}
