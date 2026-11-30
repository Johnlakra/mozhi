import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/services/audio/audio_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/settings_store.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final l = ref.watch(learningProvider);
    final pack = ref.watch(activePackProvider).valueOrNull;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Center(child: KiliMascot(size: 90, mood: KiliMood.happy)),
            const SizedBox(height: 6),
            Center(child: Text(s.name, style: AppTypography.display(size: 24))),
            Center(
              child: Text(
                'Learning ${pack?.meta.name ?? '…'} · 🔥 ${l.streak} days',
                style: AppTypography.ui(size: 12.5, color: AppColors.ink3),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                _Num('${pack == null ? 0 : l.knownCount(pack.cards)}', 'words'),
                const SizedBox(width: 10),
                _Num('${l.xp}', 'XP'),
                const SizedBox(width: 10),
                _Num('${l.streak}', 'streak'),
              ],
            ),
            const SizedBox(height: 20),
            _Row(
              icon: '🔊',
              label: 'Voice & Audio',
              value: s.voiceEnabled ? _engineLabel(s.engine) : 'Off',
              onTap: () => context.push('/voice'),
            ),
            _Row(
              icon: '🎯',
              label: 'Daily goal',
              value: s.goal.label,
              onTap: () {
                final next = DailyGoal.values[(s.goal.index + 1) % DailyGoal.values.length];
                ref.read(settingsProvider.notifier).update((x) => x.copyWith(goal: next));
              },
            ),
            _Row(icon: '🌐', label: 'My languages', value: pack?.meta.name ?? '', onTap: () => context.push('/packs')),
            _Row(
              icon: '🗣️',
              label: 'Show meanings in',
              value: const {'en': 'English', 'hi': 'हिंदी', 'pa': 'ਪੰਜਾਬੀ'}[s.baseLang] ?? 'English',
              onTap: () {
                const order = ['en', 'hi', 'pa'];
                final next = order[(order.indexOf(s.baseLang) + 1) % order.length];
                ref.read(settingsProvider.notifier).update((x) => x.copyWith(baseLang: next));
              },
            ),
            if (kDebugMode)
              _Row(icon: '🎨', label: 'Design gallery', value: 'debug', onTap: () => context.push('/gallery')),
          ],
        ),
      ),
    );
  }
}

String _engineLabel(AudioEngine e) => switch (e) {
  AudioEngine.auto => 'Auto',
  AudioEngine.offlineOnly => 'Offline only',
  AudioEngine.sarvam => 'Sarvam',
  AudioEngine.bhashini => 'Bhashini',
  AudioEngine.off => 'Off',
};

class _Num extends StatelessWidget {
  const _Num(this.v, this.l);
  final String v;
  final String l;
  @override
  Widget build(BuildContext context) => Expanded(
    child: MozhiCard(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Text(v, style: AppTypography.display(size: 22)),
          Text(l, style: AppTypography.ui(size: 11, color: AppColors.ink3)),
        ],
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value, required this.onTap});
  final String icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: MozhiCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: AppTypography.ui(weight: FontWeight.w600)),
          ),
          ScriptText(value, size: 12.5, color: AppColors.ink3, weight: FontWeight.w500),
          const Icon(Icons.chevron_right_rounded, color: AppColors.ink3),
        ],
      ),
    ),
  );
}

/// Voice & Audio — the home of voice independence.
class VoiceSettingsScreen extends ConsumerWidget {
  const VoiceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final locale = ref.watch(activePackProvider).valueOrNull?.meta.ttsLocale ?? 'ml-IN';
    const options = [AudioEngine.auto, AudioEngine.offlineOnly, AudioEngine.sarvam, AudioEngine.bhashini];
    const blurbs = {
      AudioEngine.auto: 'Cached → on-device → online',
      AudioEngine.offlineOnly: 'Never uses the network',
      AudioEngine.sarvam: 'Most natural Indic voices (needs key + internet)',
      AudioEngine.bhashini: 'Free Govt. of India voices (needs internet)',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Voice & Audio')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          MozhiCard(
            color: AppColors.tealTint,
            borderColor: AppColors.tealLine,
            child: Row(
              children: [
                const Text('💡', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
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
            child: SwitchListTile(
              title: Text('Voice features', style: AppTypography.ui(weight: FontWeight.w600)),
              value: s.voiceEnabled,
              activeThumbColor: AppColors.teal,
              onChanged: (on) => notifier.update((x) => x.copyWith(engine: on ? AudioEngine.auto : AudioEngine.off)),
            ),
          ),
          if (s.voiceEnabled) ...[
            const SizedBox(height: 18),
            const SectionLabel('Pronunciation engine'),
            MozhiCard(
              padding: EdgeInsets.zero,
              child: RadioGroup<AudioEngine>(
                groupValue: s.engine,
                onChanged: (v) => notifier.update((x) => x.copyWith(engine: v)),
                child: Column(
                  children: [
                    for (final e in options)
                      RadioListTile<AudioEngine>(
                        value: e,
                        activeColor: AppColors.orange,
                        title: Text(_engineLabel(e), style: AppTypography.ui(weight: FontWeight.w600)),
                        subtitle: Text(blurbs[e]!, style: AppTypography.ui(size: 11.5, color: AppColors.ink3)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text('Test:', style: AppTypography.ui(color: AppColors.ink2)),
                const SizedBox(width: 10),
                const ScriptText('നമസ്കാരം', size: 18),
                const Spacer(),
                ListenButton(text: 'നമസ്കാരം', locale: locale),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
