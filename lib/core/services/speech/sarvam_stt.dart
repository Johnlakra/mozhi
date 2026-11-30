import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../audio/network_status.dart';
import 'audio_capture.dart';
import 'speech_service.dart';

/// Sarvam speech-to-text settings. The key comes from `--dart-define`, never
/// from source (the same `SARVAM_API_KEY` as text-to-speech):
///
///     flutter run --dart-define=SARVAM_API_KEY=... \
///                 [--dart-define=SARVAM_STT_MODEL=saarika:v2.5] \
///                 [--dart-define=SARVAM_STT_URL=https://your-proxy/stt]
///
/// With a proxy URL (which adds the key server-side) no key is needed on the
/// device.
@immutable
class SarvamSttConfig {
  const SarvamSttConfig({this.apiKey = '', this.model = defaultModel, this.endpoint = defaultEndpoint});

  factory SarvamSttConfig.fromEnvironment() => const SarvamSttConfig(
    apiKey: String.fromEnvironment('SARVAM_API_KEY'),
    model: String.fromEnvironment('SARVAM_STT_MODEL', defaultValue: defaultModel),
    endpoint: String.fromEnvironment('SARVAM_STT_URL', defaultValue: defaultEndpoint),
  );

  // TODO(speak): confirm the current Saarika model id against a live account
  // (docs have listed saarika:v1, saarika:v2 and saarika:v2.5); override with
  // --dart-define=SARVAM_STT_MODEL meanwhile.
  static const defaultModel = 'saarika:v2.5';
  static const defaultEndpoint = 'https://api.sarvam.ai/speech-to-text';

  final String apiKey;
  final String model;
  final String endpoint;

  bool get usesProxy => endpoint != defaultEndpoint;
  bool get configured => endpoint.isNotEmpty && (apiKey.isNotEmpty || usesProxy);
}

/// Sarvam "Saarika" ASR — records a short WAV, then
/// `POST https://api.sarvam.ai/speech-to-text` (multipart: `file`, `model`,
/// `language_code`; header `api-subscription-key`) → `{transcript: ...}`.
class SarvamSpeechRecognizer implements SpeechRecognizer {
  SarvamSpeechRecognizer({
    SarvamSttConfig? config,
    required this.capture,
    NetworkStatus? network,
    Dio? dio,
    this.requestTimeout = const Duration(seconds: 10),
  }) : config = config ?? SarvamSttConfig.fromEnvironment(),
       _network = network ?? ConnectivityNetworkStatus(),
       dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 3),
               sendTimeout: const Duration(seconds: 6),
               receiveTimeout: const Duration(seconds: 8),
             ),
           );

  final SarvamSttConfig config;
  final AudioCapture capture;
  final NetworkStatus _network;
  final Dio dio;
  final Duration requestTimeout;
  String _locale = 'ml-IN';

  /// Sarvam's Indic set (BCP-47 with region).
  static const supported = {'ml', 'hi', 'bn', 'kn', 'mr', 'od', 'pa', 'ta', 'te', 'gu', 'en'};

  @override
  String get name => 'sarvam-stt';

  static String _lang(String locale) => locale.split(RegExp('[-_]')).first.toLowerCase();

  /// Sarvam wants e.g. "ml-IN".
  static String languageCode(String locale) => '${_lang(locale)}-IN';

  @override
  Future<bool> isAvailable(String locale) async =>
      config.configured && supported.contains(_lang(locale)) && await _network.isOnline();

  @override
  Stream<double> get levels => capture.levels;

  @override
  Future<void> start(String locale) async {
    if (!config.configured) throw const SpeechException(SpeechFailure.unavailable, 'no Sarvam key');
    if (!await _network.isOnline()) throw const SpeechException(SpeechFailure.offline);
    _locale = locale;
    await capture.start();
  }

  @override
  Future<String> finish() async {
    final file = await capture.stop();
    if (file == null) return '';
    try {
      final bytes = await file.readAsBytes();
      if (bytes.length < 64) return ''; // header only: silence
      return await transcribe(bytes, locale: _locale).timeout(requestTimeout);
    } on TimeoutException {
      throw const SpeechException(SpeechFailure.timeout);
    } on DioException catch (e) {
      debugPrint('[speech] sarvam-stt: ${e.type} ${e.response?.statusCode ?? ''}');
      throw SpeechException(
        e.type == DioExceptionType.connectionError ? SpeechFailure.offline : SpeechFailure.error,
        '${e.type}',
      );
    } finally {
      try {
        await file.delete();
      } catch (_) {}
    }
  }

  /// Uploads [wav] and returns the transcript. Throws on HTTP / payload errors.
  @visibleForTesting
  Future<String> transcribe(List<int> wav, {required String locale}) async {
    final form = FormData.fromMap({
      'file': MultipartFile.fromBytes(wav, filename: 'speech.wav', contentType: DioMediaType('audio', 'wav')),
      'model': config.model,
      // TODO(speak): Saarika also accepts "unknown" (auto-detect); we pin the
      // pack language so short phrases aren't misdetected as English.
      'language_code': languageCode(locale),
    });
    final res = await dio.post<Object?>(
      config.endpoint,
      data: form,
      options: Options(
        headers: {if (config.apiKey.isNotEmpty) 'api-subscription-key': config.apiKey},
        responseType: ResponseType.json,
      ),
    );
    final data = res.data;
    if (data is! Map || data['transcript'] is! String) {
      throw const SpeechException(SpeechFailure.error, 'unexpected Sarvam payload');
    }
    return data['transcript'] as String;
  }

  @override
  Future<void> cancel() => capture.cancel();

  @override
  Future<void> dispose() async {
    await capture.dispose();
    dio.close(force: true);
  }
}
