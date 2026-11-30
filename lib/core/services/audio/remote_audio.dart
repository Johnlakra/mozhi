import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart' show sha1;
import 'package:dio/dio.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import 'audio_service.dart';

/// Keys come from `--dart-define`, never from source.
abstract final class AudioKeys {
  static const sarvam = String.fromEnvironment('SARVAM_API_KEY');
  static const sarvamSpeaker = String.fromEnvironment('SARVAM_SPEAKER', defaultValue: 'anushka');
  static const sarvamModel = String.fromEnvironment('SARVAM_MODEL', defaultValue: 'bulbul:v2');
  static const bhashiniUserId = String.fromEnvironment('BHASHINI_USER_ID');
  static const bhashiniApiKey = String.fromEnvironment('BHASHINI_API_KEY');
  static const bhashiniEndpoint = String.fromEnvironment('BHASHINI_TTS_ENDPOINT');
  static const bhashiniAuth = String.fromEnvironment('BHASHINI_INFERENCE_KEY');
}

/// Shared plumbing: online check, disk cache, playback of fetched bytes.
abstract class _RemoteAudio implements AudioService {
  _RemoteAudio({Dio? dio, AudioPlayer? player, Connectivity? connectivity})
      : dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 4), receiveTimeout: const Duration(seconds: 8))),
        _player = player ?? AudioPlayer(),
        _connectivity = connectivity ?? Connectivity();

  final Dio dio;
  final AudioPlayer _player;
  final Connectivity _connectivity;

  bool get configured;

  /// Fetch audio bytes (WAV/MP3) for the request.
  Future<List<int>> synthesize(SpeechRequest request);

  @override
  Future<bool> canSpeak(SpeechRequest request) async {
    if (!configured) return false;
    if (await _cacheFile(request).then((f) => f.exists())) return true;
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  @override
  Future<bool> speak(SpeechRequest request) async {
    final file = await _cacheFile(request);
    if (!await file.exists()) {
      final bytes = await synthesize(request);
      if (bytes.isEmpty) return false;
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
    }
    await _player.setFilePath(file.path);
    await _player.setSpeed(request.slow ? 0.75 : 1.0);
    await _player.play();
    return true;
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();

  Future<File> _cacheFile(SpeechRequest r) async {
    final dir = await getApplicationSupportDirectory();
    final hash = sha1.convert(utf8.encode('$name|${r.cacheKey}')).toString();
    return File('${dir.path}/tts_cache/$name/$hash.wav');
  }
}

/// Sarvam "Bulbul" TTS — natural Indic voices incl. Malayalam (ml-IN).
/// POST https://api.sarvam.ai/text-to-speech → JSON { audios: [base64 WAV] }.
class SarvamAudio extends _RemoteAudio {
  SarvamAudio({super.dio, super.player, super.connectivity});

  @override
  String get name => 'sarvam';

  @override
  bool get configured => AudioKeys.sarvam.isNotEmpty;

  @override
  Future<List<int>> synthesize(SpeechRequest request) async {
    final res = await dio.post<Map<String, dynamic>>(
      'https://api.sarvam.ai/text-to-speech',
      options: Options(headers: {
        'api-subscription-key': AudioKeys.sarvam,
        'Content-Type': 'application/json',
      }),
      data: {
        'text': request.text,
        'target_language_code': request.locale,
        'speaker': AudioKeys.sarvamSpeaker,
        'model': AudioKeys.sarvamModel,
        if (request.slow) 'pace': 0.75,
      },
    );
    final audios = (res.data?['audios'] as List?)?.cast<String>() ?? const [];
    if (audios.isEmpty) return const [];
    return base64Decode(audios.join());
  }
}

/// Bhashini (Govt. of India, ULCA) — free Indic TTS. Requires a registered
/// user id + API key; the pipeline/inference endpoint and key are resolved once
/// via ULCA's pipeline config and passed in with --dart-define.
/// Phase 4 (@mozhi-audio-voice) wires the automatic pipeline lookup.
class BhashiniAudio extends _RemoteAudio {
  BhashiniAudio({super.dio, super.player, super.connectivity});

  @override
  String get name => 'bhashini';

  @override
  bool get configured => AudioKeys.bhashiniEndpoint.isNotEmpty && AudioKeys.bhashiniAuth.isNotEmpty;

  @override
  Future<List<int>> synthesize(SpeechRequest request) async {
    final lang = request.locale.split('-').first;
    final res = await dio.post<Map<String, dynamic>>(
      AudioKeys.bhashiniEndpoint,
      options: Options(headers: {'Authorization': AudioKeys.bhashiniAuth}),
      data: {
        'pipelineTasks': [
          {
            'taskType': 'tts',
            'config': {
              'language': {'sourceLanguage': lang},
              'gender': 'female',
            },
          },
        ],
        'inputData': {
          'input': [
            {'source': request.text},
          ],
        },
      },
    );
    final out = (res.data?['pipelineResponse'] as List?)?.first as Map?;
    final audio = (out?['audio'] as List?)?.first as Map?;
    final content = audio?['audioContent'] as String?;
    if (content == null || content.isEmpty) return const [];
    return base64Decode(content);
  }
}
