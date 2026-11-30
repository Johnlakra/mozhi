import 'audio_cache.dart';
import 'audio_service.dart';
import 'clip_player.dart';
import 'local_audio.dart';
import 'network_status.dart';
import 'remote_audio.dart';

/// Wires the real engines into the fallback chain:
/// cached clip → on-device TTS → Sarvam → Bhashini → (silent).
///
/// This is the only place that names concrete engines; everything else
/// depends on [AudioService] / [AudioResolver]. Nothing here touches a
/// platform plugin or the network until audio is actually requested.
AudioResolver createAudioResolver({AudioEngine engine = AudioEngine.auto}) {
  final player = JustAudioClipPlayer();
  final cache = AudioDiskCache();
  final network = ConnectivityNetworkStatus();
  final sarvam = SarvamAudio(cache: cache, player: player, network: network);
  final bhashini = BhashiniAudio(cache: cache, player: player, network: network);
  return AudioResolver(
    // Replays bundled clips and anything fetched online before, offline.
    cached: CachedClipAudio(player: player, cache: cache, voices: [sarvam.voiceId, bhashini.voiceId]),
    device: DeviceTtsAudio(),
    sarvam: sarvam,
    bhashini: bhashini,
    engine: engine,
    cache: cache,
    availabilityChanges: network.changes,
  );
}
