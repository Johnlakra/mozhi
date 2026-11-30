import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/services/audio/audio_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'voice_providers.dart';

String engineLabel(AudioEngine e) => switch (e) {
  AudioEngine.auto => 'Auto',
  AudioEngine.offlineOnly => 'Offline only',
  AudioEngine.sarvam => 'Sarvam',
  AudioEngine.bhashini => 'Bhashini',
  AudioEngine.off => 'Off',
};

/// 22 · Voice & Audio — the home of voice independence: one master switch,
/// the engine picker (with live readiness), a test phrase and the cache of
/// downloaded pronunciations. Nothing here is ever required to learn.
class VoiceSettingsScreen extends ConsumerWidget {
  const VoiceSettingsScreen({super.key});

  static const _options = [AudioEngine.auto, AudioEngine.offlineOnly, AudioEngine.sarvam, AudioEngine.bhashini];
  static const _blurbs = {
    AudioEngine.auto: 'Cached → on-device → online',
    AudioEngine.offlineOnly: 'Never uses the network',
    AudioEngine.sarvam: 'Most natural Indic voices (needs key + internet)',
    AudioEngine.bhashini: 'Free Govt. of India voices (needs key + internet)',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final locale = ref.watch(activePackProvider).valueOrNull?.meta.ttsLocale ?? 'ml-IN';
    final status = ref.watch(audioEngineStatusProvider).valueOrNull;
    final available = ref.watch(audioAvailableProvider);
    final cacheBytes = ref.watch(audioCacheSizeProvider).valueOrNull ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Voice & Audio')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
        children: [
          MozhiCard(
            color: AppColors.tealTint,
            borderColor: AppColors.tealLine,
            child: Row(
              children: [
                Text('💡', style: AppTypography.ui(size: 18)),
                const SizedBox(width: AppSpace.sm + 2),
                Expanded(
                  child: Text(
                    'Voice is optional. Turn it off and every card, quiz and milestone still works — fully offline.',
                    style: AppTypography.ui(size: 12.5, color: AppColors.tealDeep),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          MozhiCard(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Material(
              type: MaterialType.transparency,
              child: SwitchListTile(
                title: Text('Voice features', style: AppTypography.ui(weight: FontWeight.w600)),
                subtitle: Text(
                  s.voiceEnabled ? 'Listen buttons and speaking practice are on' : 'Silent mode: reading versions only',
                  style: AppTypography.ui(size: 11.5, color: AppColors.ink3),
                ),
                value: s.voiceEnabled,
                activeThumbColor: AppColors.teal,
                onChanged: (on) => notifier.update(
                  (x) => x.copyWith(voiceOn: on, engine: x.engine == AudioEngine.off ? AudioEngine.auto : null),
                ),
              ),
            ),
          ),
          if (s.voiceEnabled) ...[
            const SizedBox(height: AppSpace.lg + 2),
            const SectionLabel('Pronunciation engine'),
            MozhiCard(
              padding: EdgeInsets.zero,
              child: Material(
                type: MaterialType.transparency,
                child: RadioGroup<AudioEngine>(
                  groupValue: s.engine,
                  onChanged: (v) => notifier.update((x) => x.copyWith(engine: v)),
                  child: Column(
                    children: [
                      for (final e in _options)
                        RadioListTile<AudioEngine>(
                          key: Key('engine-${e.name}'),
                          value: e,
                          activeColor: AppColors.orange,
                          title: Text(engineLabel(e), style: AppTypography.ui(weight: FontWeight.w600)),
                          subtitle: Text(_blurbs[e]!, style: AppTypography.ui(size: 11.5, color: AppColors.ink3)),
                          secondary: status == null ? null : _ReadyTag(ready: engineReady(e, status)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              'If an engine can\'t speak, Mozhi quietly tries the next one — and stays silent if none can.',
              style: AppTypography.ui(size: 11.5, color: AppColors.ink3),
            ),
            const SizedBox(height: AppSpace.lg + 2),
            MozhiCard(
              child: available
                  ? Row(
                      children: [
                        Text('Test', style: AppTypography.ui(color: AppColors.ink2)),
                        const SizedBox(width: AppSpace.sm + 2),
                        const ScriptText('നമസ്കാരം', size: 18),
                        const Spacer(),
                        ListenButton(text: 'നമസ്കാരം', locale: locale),
                      ],
                    )
                  : Text(
                      'No voice is available on this device right now — that\'s fine, everything works in silent '
                      'mode. Install a Malayalam voice or connect to the internet to hear words.',
                      style: AppTypography.ui(size: 12, color: AppColors.ink2),
                    ),
            ),
          ],
          const SizedBox(height: AppSpace.lg + 2),
          const SectionLabel('Storage'),
          MozhiCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Downloaded pronunciations', style: AppTypography.ui(weight: FontWeight.w600)),
                      Text(
                        cacheBytes == 0 ? 'Nothing cached' : formatBytes(cacheBytes),
                        style: AppTypography.ui(size: 11.5, color: AppColors.ink3),
                      ),
                    ],
                  ),
                ),
                MozhiButton.ghost(
                  key: const Key('clear-audio-cache'),
                  label: 'Clear',
                  expand: false,
                  dense: true,
                  onPressed: cacheBytes == 0
                      ? null
                      : () async {
                          await clearAudioCache(ref);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                              .showSnackBar(const SnackBar(content: Text('Audio cache cleared.')));
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadyTag extends StatelessWidget {
  const _ReadyTag({required this.ready});
  final bool ready;

  @override
  Widget build(BuildContext context) => MozhiPill(
    ready ? 'Ready' : 'Unavailable',
    bg: ready ? AppColors.okTint : AppColors.sand,
    fg: ready ? AppColors.ok : AppColors.ink3,
  );
}
