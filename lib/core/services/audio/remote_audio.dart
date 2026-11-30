import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'audio_cache.dart';
import 'audio_service.dart';
import 'clip_player.dart';
import 'network_status.dart';

/// Sarvam settings. Keys come from `--dart-define`, never from source:
///
///     flutter run --dart-define=SARVAM_API_KEY=... \
///                 [--dart-define=SARVAM_MODEL=bulbul:v3] \
///                 [--dart-define=SARVAM_SPEAKER=kavitha] \
///                 [--dart-define=SARVAM_TTS_URL=https://your-proxy/tts]
///
/// With a proxy URL (which adds the key server-side) no key is needed on the
/// device. The speaker must belong to the model.
@immutable
class SarvamConfig {
  const SarvamConfig({
    this.apiKey = '',
    this.model = defaultModel,
    this.speaker = defaultSpeaker,
    this.endpoint = defaultEndpoint,
  });

  factory SarvamConfig.fromEnvironment() => const SarvamConfig(
    apiKey: String.fromEnvironment('SARVAM_API_KEY'),
    model: String.fromEnvironment('SARVAM_MODEL', defaultValue: defaultModel),
    speaker: String.fromEnvironment('SARVAM_SPEAKER', defaultValue: defaultSpeaker),
    endpoint: String.fromEnvironment('SARVAM_TTS_URL', defaultValue: defaultEndpoint),
  );

  static const defaultModel = 'bulbul:v3';
  static const defaultSpeaker = 'kavitha';
  static const defaultEndpoint = 'https://api.sarvam.ai/text-to-speech';

  final String apiKey;
  final String model;
  final String speaker;
  final String endpoint;

  bool get usesProxy => endpoint != defaultEndpoint;
  bool get configured => endpoint.isNotEmpty && (apiKey.isNotEmpty || usesProxy);
}

/// Bhashini (Govt. of India, ULCA) settings, all from `--dart-define`.
///
/// Two ways to configure:
/// 1. `BHASHINI_USER_ID` + `BHASHINI_API_KEY` (ULCA profile) — the app looks
///    up the TTS service + inference endpoint once per language via the ULCA
///    pipeline config call; or
/// 2. `BHASHINI_TTS_ENDPOINT` + `BHASHINI_INFERENCE_KEY` (+ optional
///    `BHASHINI_SERVICE_ID`) — a pre-resolved inference endpoint or a proxy.
@immutable
class BhashiniConfig {
  const BhashiniConfig({
    this.userId = '',
    this.ulcaApiKey = '',
    this.pipelineId = defaultPipelineId,
    this.inferenceEndpoint = '',
    this.inferenceKey = '',
    this.serviceId = '',
    this.gender = 'female',
    this.configEndpoint = defaultConfigEndpoint,
  });

  factory BhashiniConfig.fromEnvironment() => const BhashiniConfig(
    userId: String.fromEnvironment('BHASHINI_USER_ID'),
    ulcaApiKey: String.fromEnvironment('BHASHINI_API_KEY'),
    pipelineId: String.fromEnvironment('BHASHINI_PIPELINE_ID', defaultValue: defaultPipelineId),
    inferenceEndpoint: String.fromEnvironment('BHASHINI_TTS_ENDPOINT'),
    inferenceKey: String.fromEnvironment('BHASHINI_INFERENCE_KEY'),
    serviceId: String.fromEnvironment('BHASHINI_SERVICE_ID'),
  );

  /// MeitY's public pipeline id from the Bhashini docs.
  static const defaultPipelineId = '64392f96daac500b55c543cd';
  static const defaultConfigEndpoint = 'https://meity-auth.ulcacontrib.org/ulca/apis/v0/model/getModelsPipeline';

  final String userId;
  final String ulcaApiKey;
  final String pipelineId;
  final String inferenceEndpoint;
  final String inferenceKey;
  final String serviceId;
  final String gender;
  final String configEndpoint;

  bool get hasDirectEndpoint => inferenceEndpoint.isNotEmpty && inferenceKey.isNotEmpty;
  bool get hasUlcaProfile => userId.isNotEmpty && ulcaApiKey.isNotEmpty;
  bool get configured => hasDirectEndpoint || hasUlcaProfile;
}

/// Shared plumbing for online engines: key + network gating, a fast hard
/// timeout, de-duplicated fetches, the disk cache, and playback.
abstract class RemoteTtsAudio implements AudioService, RemoteVoice {
  RemoteTtsAudio({
    required this.cache,
    required this.player,
    NetworkStatus? network,
    Dio? dio,
    this.fetchTimeout = const Duration(seconds: 5),
  }) : _network = network ?? ConnectivityNetworkStatus(),
       dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 3),
               sendTimeout: const Duration(seconds: 3),
               receiveTimeout: const Duration(seconds: 5),
             ),
           );

  final Dio dio;
  final AudioDiskCache cache;
  final ClipPlayer player;
  final NetworkStatus _network;

  /// Hard cap on one online synthesis, so a slow network falls through fast.
  final Duration fetchTimeout;
  final Map<String, Future<File?>> _inFlight = {};

  /// Key / endpoint present.
  bool get configured;

  /// Languages this engine can voice (BCP-47-ish, e.g. "ml-IN").
  bool supports(String locale);

  /// Fetch audio bytes (WAV) for the request. May throw; callers guard.
  @protected
  Future<List<int>> synthesize(SpeechRequest request);

  String _key(SpeechRequest r) => AudioDiskCache.keyFor(text: r.text, locale: r.locale, voice: voiceId);

  @override
  Future<bool> isAvailable(String locale) async => configured && supports(locale) && await _network.isOnline();

  @override
  Future<bool> canSpeak(SpeechRequest request) async {
    if (!configured || !supports(request.locale) || request.text.trim().isEmpty) return false;
    if (await cache.lookup(request.locale, _key(request)) != null) return true;
    return _network.isOnline();
  }

  @override
  Future<bool> speak(SpeechRequest request) async {
    final file = await _fetch(request);
    if (file == null) return false;
    await player.playFile(file.path, speed: request.slow ? 0.75 : 1.0);
    return true;
  }

  @override
  Future<void> prime(SpeechRequest request) async {
    if (await canSpeak(request)) await _fetch(request);
  }

  /// Cached file, or fetch → cache → file. Null on any failure (never throws).
  Future<File?> _fetch(SpeechRequest request) {
    final key = _key(request);
    // Note: the callback must not return the removed future, or whenComplete
    // would wait on itself.
    return _inFlight[key] ??= _fetchUncached(request, key).whenComplete(() {
      _inFlight.remove(key);
    });
  }

  Future<File?> _fetchUncached(SpeechRequest request, String key) async {
    try {
      final hit = await cache.lookup(request.locale, key);
      if (hit != null) return hit;
      final bytes = await synthesize(request).timeout(fetchTimeout);
      if (bytes.isEmpty) return null;
      return await cache.write(request.locale, key, bytes);
    } catch (e) {
      if (e is DioException) {
        // Status + the server's error message (never the request headers, so no key).
        final body = e.response?.data?.toString() ?? '';
        final detail = body.length > 300 ? '${body.substring(0, 300)}…' : body;
        debugPrint('[audio] $name unavailable: ${e.type} ${e.response?.statusCode ?? ''} $detail');
      } else {
        debugPrint('[audio] $name unavailable: ${e.runtimeType}');
      }
      return null;
    }
  }

  @override
  Future<void> stop() => player.stop();

  /// The player is shared and owned by [CachedClipAudio].
  @override
  Future<void> dispose() async => dio.close(force: true);
}

/// Sarvam "Bulbul" TTS — natural Indic voices incl. Malayalam (ml-IN).
/// `POST https://api.sarvam.ai/text-to-speech`, header `api-subscription-key`,
/// body `{text, target_language_code, speaker, model}` → `{audios: [base64 WAV]}`.
class SarvamAudio extends RemoteTtsAudio {
  SarvamAudio({
    SarvamConfig? config,
    required super.cache,
    required super.player,
    super.network,
    super.dio,
    super.fetchTimeout,
  }) : config = config ?? SarvamConfig.fromEnvironment();

  final SarvamConfig config;

  static const languages = {
    'bn-IN',
    'en-IN',
    'gu-IN',
    'hi-IN',
    'kn-IN',
    'ml-IN',
    'mr-IN',
    'od-IN',
    'pa-IN',
    'ta-IN',
    'te-IN',
  };

  /// Bulbul's per-request text limit (v2: 1500 chars).
  static const maxChars = 1500;

  @override
  String get name => 'sarvam';

  @override
  String get voiceId => 'sarvam/${config.model}/${config.speaker}';

  @override
  bool get configured => config.configured;

  @override
  bool supports(String locale) => languages.contains(locale);

  @override
  Future<List<int>> synthesize(SpeechRequest request) async {
    final text = request.text.trim();
    final res = await dio.post<Object?>(
      config.endpoint,
      options: Options(
        headers: {if (config.apiKey.isNotEmpty) 'api-subscription-key': config.apiKey},
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
      data: {
        'text': text.length > maxChars ? text.substring(0, maxChars) : text,
        'target_language_code': request.locale,
        'speaker': config.speaker,
        'model': config.model,
      },
    );
    final data = res.data;
    final audios = data is Map ? data['audios'] : null;
    // Each entry is a complete base64 WAV; short learner texts yield one.
    if (audios is! List || audios.isEmpty || audios.first is! String) return const [];
    return base64Decode(audios.first as String);
  }
}

/// Bhashini (Govt. of India, ULCA) — free Indic TTS, the last online fallback.
///
/// Flow (per the Bhashini/ULCA docs): (1) pipeline config call with `userID`
/// + `ulcaApiKey` returns the inference callback URL, its auth header and the
/// TTS `serviceId` for a language; (2) compute call returns
/// `pipelineResponse[0].audio[0].audioContent` (base64 WAV).
///
/// TODO(audio): verify the request/response shapes against a live Bhashini
/// account — they're implemented from the public docs and unit-tested against
/// a fake. Without keys this engine reports unavailable and is skipped.
class BhashiniAudio extends RemoteTtsAudio {
  BhashiniAudio({
    BhashiniConfig? config,
    required super.cache,
    required super.player,
    super.network,
    super.dio,
    super.fetchTimeout,
  }) : config = config ?? BhashiniConfig.fromEnvironment();

  final BhashiniConfig config;
  final Map<String, Future<_BhashiniTarget?>> _targets = {};

  static const languages = {
    'as',
    'bn',
    'brx',
    'en',
    'gu',
    'hi',
    'kn',
    'ml',
    'mni',
    'mr',
    'or',
    'pa',
    'raj',
    'ta',
    'te',
  };

  @override
  String get name => 'bhashini';

  @override
  String get voiceId => 'bhashini/${config.serviceId.isEmpty ? config.pipelineId : config.serviceId}/${config.gender}';

  @override
  bool get configured => config.configured;

  @override
  bool supports(String locale) => languages.contains(_lang(locale));

  static String _lang(String locale) => locale.split(RegExp('[-_]')).first.toLowerCase();

  @override
  Future<List<int>> synthesize(SpeechRequest request) async {
    final lang = _lang(request.locale);
    final target = await _targetFor(lang);
    if (target == null) return const [];
    final res = await dio.post<Object?>(
      target.url,
      options: Options(
        headers: {target.headerName: target.headerValue},
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
      ),
      data: {
        'pipelineTasks': [
          {
            'taskType': 'tts',
            'config': {
              'language': {'sourceLanguage': lang},
              if (target.serviceId.isNotEmpty) 'serviceId': target.serviceId,
              'gender': config.gender,
              'samplingRate': 22050,
            },
          },
        ],
        'inputData': {
          'input': [
            {'source': request.text.trim()},
          ],
        },
      },
    );
    final content = _dig(res.data, ['pipelineResponse', 0, 'audio', 0, 'audioContent']);
    if (content is! String || content.isEmpty) return const [];
    return base64Decode(content);
  }

  Future<_BhashiniTarget?> _targetFor(String lang) {
    if (config.hasDirectEndpoint) {
      return Future.value(
        _BhashiniTarget(config.inferenceEndpoint, 'Authorization', config.inferenceKey, config.serviceId),
      );
    }
    // Cache successful lookups only; a failed one is retried next time.
    final f = _targets[lang] ??= _lookup(lang);
    return f.then((t) {
      if (t == null) _targets.remove(lang);
      return t;
    });
  }

  Future<_BhashiniTarget?> _lookup(String lang) async {
    try {
      final res = await dio.post<Object?>(
        config.configEndpoint,
        options: Options(
          headers: {'userID': config.userId, 'ulcaApiKey': config.ulcaApiKey},
          contentType: Headers.jsonContentType,
          responseType: ResponseType.json,
        ),
        data: {
          'pipelineTasks': [
            {
              'taskType': 'tts',
              'config': {
                'language': {'sourceLanguage': lang},
              },
            },
          ],
          'pipelineRequestConfig': {'pipelineId': config.pipelineId},
        },
      );
      final data = res.data;
      final url = _dig(data, ['pipelineInferenceAPIEndPoint', 'callbackUrl']);
      final keyName = _dig(data, ['pipelineInferenceAPIEndPoint', 'inferenceApiKey', 'name']);
      final keyValue = _dig(data, ['pipelineInferenceAPIEndPoint', 'inferenceApiKey', 'value']);
      final serviceId = _dig(data, ['pipelineResponseConfig', 0, 'config', 0, 'serviceId']);
      if (url is! String || keyName is! String || keyValue is! String) return null;
      return _BhashiniTarget(url, keyName, keyValue, serviceId is String ? serviceId : config.serviceId);
    } catch (e) {
      debugPrint('[audio] bhashini pipeline lookup failed: ${e.runtimeType}');
      return null;
    }
  }

  static Object? _dig(Object? node, List<Object> path) {
    for (final p in path) {
      if (p is String && node is Map) {
        node = node[p];
      } else if (p is int && node is List && node.length > p) {
        node = node[p];
      } else {
        return null;
      }
    }
    return node;
  }
}

class _BhashiniTarget {
  const _BhashiniTarget(this.url, this.headerName, this.headerValue, this.serviceId);
  final String url;
  final String headerName;
  final String headerValue;
  final String serviceId;
}
