// Plugin-free, network-free speech doubles.
import 'dart:async';
import 'dart:io';

import 'package:mozhi/core/services/speech/audio_capture.dart';
import 'package:mozhi/core/services/speech/speech_service.dart';

/// A recogniser that "hears" whatever [say] returns.
class FakeRecognizer implements SpeechRecognizer {
  FakeRecognizer({this.name = 'fake-stt', this.available = true, this.say, this.startThrows, this.finishHangs = false});

  @override
  final String name;
  bool available;
  String Function()? say;
  final Object? startThrows;
  final bool finishHangs;
  final List<String> calls = [];
  final _levels = StreamController<double>.broadcast();

  @override
  Future<bool> isAvailable(String locale) async {
    calls.add('available');
    return available;
  }

  @override
  Future<void> start(String locale) async {
    calls.add('start:$locale');
    if (startThrows != null) throw startThrows!;
    _levels
      ..add(0.2)
      ..add(0.7)
      ..add(0.4);
  }

  @override
  Stream<double> get levels => _levels.stream;

  @override
  Future<String> finish() async {
    calls.add('finish');
    if (finishHangs) await Completer<void>().future;
    return say?.call() ?? '';
  }

  @override
  Future<void> cancel() async => calls.add('cancel');

  @override
  Future<void> dispose() async {}
}

/// Records nothing; hands back a small fake WAV file.
class FakeCapture implements AudioCapture {
  FakeCapture({this.bytes, this.startThrows = false});
  final List<int>? bytes;
  final bool startThrows;
  final List<String> calls = [];

  @override
  Future<void> start() async {
    calls.add('start');
    if (startThrows) throw Exception('no mic');
  }

  @override
  Stream<double> get levels => const Stream.empty();

  @override
  Future<File?> stop() async {
    calls.add('stop');
    final b = bytes;
    if (b == null) return null;
    final dir = await Directory.systemTemp.createTemp('mozhi_stt_test');
    return File('${dir.path}/clip.wav')..writeAsBytesSync(b);
  }

  @override
  Future<void> cancel() async => calls.add('cancel');

  @override
  Future<void> dispose() async {}
}

/// Counts permission prompts.
class CountingMic implements MicAccess {
  CountingMic(this.answer);
  final MicPermission answer;
  int requests = 0;
  @override
  Future<MicPermission> request() async {
    requests++;
    return answer;
  }
}
