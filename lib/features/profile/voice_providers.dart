import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/services/audio/audio_service.dart';

/// Locale of the active pack, for voice probes.
final _voiceLocaleProvider = Provider<String>(
  (ref) => ref.watch(activePackProvider.select((p) => p.valueOrNull?.meta.ttsLocale)) ?? 'ml-IN',
);

/// Per-backend readiness (cached clip / device TTS / Sarvam / Bhashini) for
/// the Voice & Audio screen. Each check is time-boxed by the resolver.
final audioEngineStatusProvider = FutureProvider.autoDispose<Map<String, bool>>((ref) async {
  if (!ref.watch(voiceEnabledProvider)) return const {};
  ref.watch(audioNetworkChangesProvider);
  return ref.watch(audioServiceProvider).status(ref.watch(_voiceLocaleProvider));
});

/// Whether each picker option has a usable voice right now (any backend in
/// its chain), derived from [audioEngineStatusProvider].
bool engineReady(AudioEngine engine, Map<String, bool> status) {
  bool ok(String name) => status[name] ?? false;
  return switch (engine) {
    AudioEngine.auto => status.values.any((v) => v),
    AudioEngine.offlineOnly => ok('cached-clip') || ok('device-tts'),
    AudioEngine.sarvam => ok('sarvam'),
    AudioEngine.bhashini => ok('bhashini'),
    AudioEngine.off => false,
  };
}

/// Size of downloaded (online) pronunciations on disk.
final audioCacheSizeProvider = FutureProvider.autoDispose<int>(
  (ref) => ref.watch(audioServiceProvider).cacheSizeBytes(),
);

/// Deletes downloaded pronunciations and refreshes everything that depends
/// on them. Never throws.
Future<void> clearAudioCache(WidgetRef ref) async {
  await ref.read(audioServiceProvider).clearCache();
  ref
    ..invalidate(audioCacheSizeProvider)
    ..invalidate(audioEngineStatusProvider)
    ..invalidate(audioProbeProvider);
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
