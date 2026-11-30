import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/services/audio/audio_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

String engineLabel(AudioEngine e) => switch (e) {
  AudioEngine.auto => 'Auto',
  AudioEngine.offlineOnly => 'Offline only',
  AudioEngine.sarvam => 'Sarvam',
  AudioEngine.bhashini => 'Bhashini',
  AudioEngine.off => 'Off',
};

/// 22 · Voice & Audio — the home of voice independence: one master switch
/// and the engine picker. Phase 4 (@mozhi-audio-voice) hardens the engines
/// behind it (caching, keys, availability).
class VoiceSettingsScreen extends ConsumerWidget {
  const VoiceSettingsScreen({super.key});

  static const _options = [AudioEngine.auto, AudioEngine.offlineOnly, AudioEngine.sarvam, AudioEngine.bhashini];
  static const _blurbs = {
    AudioEngine.auto: 'Cached → on-device → online',
    AudioEngine.offlineOnly: 'Never uses the network',
    AudioEngine.sarvam: 'Most natural Indic voices (needs key + internet)',
    AudioEngine.bhashini: 'Free Govt. of India voices (needs internet)',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final locale = ref.watch(activePackProvider).valueOrNull?.meta.ttsLocale ?? 'ml-IN';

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
                onChanged: (on) => notifier.update((x) => x.copyWith(engine: on ? AudioEngine.auto : AudioEngine.off)),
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
                          value: e,
                          activeColor: AppColors.orange,
                          title: Text(engineLabel(e), style: AppTypography.ui(weight: FontWeight.w600)),
                          subtitle: Text(_blurbs[e]!, style: AppTypography.ui(size: 11.5, color: AppColors.ink3)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.lg + 2),
            MozhiCard(
              child: Row(
                children: [
                  Text('Test', style: AppTypography.ui(color: AppColors.ink2)),
                  const SizedBox(width: AppSpace.sm + 2),
                  const ScriptText('നമസ്കാരം', size: 18),
                  const Spacer(),
                  ListenButton(text: 'നമസ്കാരം', locale: locale),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
