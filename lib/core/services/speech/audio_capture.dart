import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import 'speech_service.dart';

/// Records a short clip to a file (for online recognisers that take audio
/// uploads). Behind an interface so tests never touch the mic plugin.
abstract class AudioCapture {
  /// Starts recording. Throws if there is no usable mic.
  Future<void> start();

  /// 0..1 input level while recording.
  Stream<double> get levels;

  /// Stops and returns the recorded file (null if nothing was captured).
  Future<File?> stop();

  /// Stops and deletes the recording.
  Future<void> cancel();

  Future<void> dispose();
}

/// `record` 7.x backed capture: 16 kHz mono WAV in the temp dir. The
/// recorder plugin is created lazily — nothing is touched until the learner
/// taps the mic.
class RecordAudioCapture implements AudioCapture {
  RecordAudioCapture({AudioRecorder Function()? recorder}) : _make = recorder ?? AudioRecorder.new;

  final AudioRecorder Function() _make;
  AudioRecorder? _rec;
  String? _path;
  StreamSubscription<double>? _ampSub;
  final _levels = StreamController<double>.broadcast();

  static const config = RecordConfig(encoder: AudioEncoder.wav, sampleRate: 16000, numChannels: 1);

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<void> start() async {
    final rec = _rec ??= _make();
    if (!await rec.isEncoderSupported(config.encoder)) {
      throw const SpeechException(SpeechFailure.noMic, 'wav encoder unsupported');
    }
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/mozhi_speak_${DateTime.now().microsecondsSinceEpoch}.wav';
    await rec.start(config, path: path);
    _path = path;
    unawaited(_ampSub?.cancel());
    _ampSub = rec
        .onAmplitudeChanged(const Duration(milliseconds: 100))
        // dBFS (≈ -60 quiet … 0 loud) → 0..1
        .map((a) => ((a.current + 60) / 60).clamp(0.0, 1.0).toDouble())
        .listen(_levels.add, onError: (Object _) {});
  }

  @override
  Future<File?> stop() async {
    unawaited(_ampSub?.cancel());
    _ampSub = null;
    final rec = _rec;
    if (rec == null) return null;
    final path = await rec.stop() ?? _path;
    _path = null;
    if (path == null) return null;
    final f = File(path);
    return await f.exists() ? f : null;
  }

  @override
  Future<void> cancel() async {
    unawaited(_ampSub?.cancel());
    _ampSub = null;
    final path = _path;
    _path = null;
    try {
      await _rec?.cancel();
    } catch (_) {}
    if (path != null) {
      try {
        await File(path).delete();
      } catch (_) {}
    }
  }

  @override
  Future<void> dispose() async {
    await cancel();
    await _rec?.dispose();
    _rec = null;
    await _levels.close();
  }
}

/// permission_handler-backed mic permission. Only [request] exists, and the
/// Speak screen calls it only when the learner taps 🎤.
class PermissionHandlerMicAccess implements MicAccess {
  const PermissionHandlerMicAccess();

  @override
  Future<MicPermission> request() async {
    try {
      final status = await Permission.microphone.request();
      if (status.isGranted || status.isLimited) return MicPermission.granted;
      if (status.isPermanentlyDenied || status.isRestricted) return MicPermission.blocked;
      return MicPermission.denied;
    } catch (_) {
      // No permission plugin on this platform / no mic hardware.
      return MicPermission.unavailable;
    }
  }
}
