import '../audio/audio_service.dart' show AudioEngine;
import '../audio/network_status.dart';
import 'audio_capture.dart';
import 'device_stt.dart';
import 'sarvam_stt.dart';
import 'speech_service.dart';

/// Wires the real recognisers: Sarvam online (record → upload) → on-device.
///
/// The only place that names concrete speech engines. Nothing here touches
/// the mic, a permission prompt or the network until the learner taps 🎤.
SpeechResolver createSpeechResolver({AudioEngine engine = AudioEngine.auto}) => SpeechResolver(
  mic: const PermissionHandlerMicAccess(),
  online: SarvamSpeechRecognizer(capture: RecordAudioCapture(), network: ConnectivityNetworkStatus()),
  device: DeviceSpeechRecognizer(),
  engine: engine,
);
