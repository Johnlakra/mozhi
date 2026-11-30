import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'roleplay_scripts.dart';
import 'speak_providers.dart';

/// 15 · Speak practice — open from day one, never gated. Works with no mic,
/// no network and voice off: listen (optional) → say it → "I said it!".
/// The 🎤 control appears only when audio is available; Phase 5 wires it to
/// record → ASR → an encouraging score.
class SpeakScreen extends ConsumerWidget {
  const SpeakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = ref.watch(currentPhraseProvider);
    final practice = ref.watch(speakPracticeProvider);
    final audio = ref.watch(audioAvailableProvider);
    final locale = ref.watch(activePackProvider).valueOrNull?.meta.ttsLocale ?? 'ml-IN';
    final notifier = ref.read(speakPracticeProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Speak')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
        children: [
          MozhiCard(
            gradient: AppColors.speakGradient,
            padding: const EdgeInsets.all(AppSpace.xl - 4),
            child: card == null
                ? const SizedBox(height: 160, child: Center(child: CircularProgressIndicator()))
                : Column(
                    children: [
                      Text('Say this out loud', style: AppTypography.ui(size: 13, color: AppColors.ink3)),
                      const SizedBox(height: AppSpace.sm),
                      const KiliMascot(size: 88, mood: KiliMood.listening),
                      const SizedBox(height: AppSpace.md),
                      ScriptText(card.front, size: 32, color: AppColors.plum, align: TextAlign.center),
                      const SizedBox(height: AppSpace.xs),
                      Text(card.roman, style: AppTypography.ui(size: 16, weight: FontWeight.w700)),
                      Text(card.meaning('en'), style: AppTypography.ui(color: AppColors.ink2)),
                      const SizedBox(height: AppSpace.lg),
                      if (audio)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ListenButton(text: card.front, locale: locale, clipPath: card.audioPath),
                            const SizedBox(width: AppSpace.md),
                            ListenButton(
                              text: card.front,
                              locale: locale,
                              clipPath: card.audioPath,
                              slow: true,
                              filled: false,
                            ),
                            const SizedBox(width: AppSpace.lg),
                            MicButton(
                              size: 56,
                              onPressed: () => ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Kili will score your speech soon. For now, say it and tap 'I said it!'",
                                    ),
                                  ),
                                ),
                            ),
                          ],
                        )
                      else
                        Text(
                          'Voice is off — read it aloud from the script.',
                          style: AppTypography.ui(size: 12.5, color: AppColors.ink3),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: AppSpace.md),
          MozhiCard(
            color: AppColors.okTint,
            borderColor: AppColors.okLine,
            child: Row(
              children: [
                Text('💡', style: AppTypography.ui(size: 20)),
                const SizedBox(width: AppSpace.sm + 2),
                Expanded(
                  child: Text(
                    "Don't worry about perfect. If a local would understand you, that's a win.",
                    style: AppTypography.ui(size: 12.5, color: AppColors.tealDeep),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md + 2),
          Row(
            children: [
              Expanded(
                child: MozhiButton.ghost(label: 'Skip', onPressed: card == null ? null : notifier.skip),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                flex: 2,
                child: MozhiButton(
                  label: 'I said it!',
                  icon: Icons.check_rounded,
                  onPressed: card == null
                      ? null
                      : () {
                          HapticFeedback.lightImpact();
                          notifier.markSaid();
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: MozhiBar(
                  value: practice.said / SpeakPracticeNotifier.dailyTarget,
                  gradient: AppColors.growGradient,
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Text(
                practice.said >= SpeakPracticeNotifier.dailyTarget
                    ? 'Kollam! ${practice.said} said'
                    : 'Said ${practice.said} of ${SpeakPracticeNotifier.dailyTarget}',
                style: AppTypography.ui(size: 12, color: AppColors.ink3),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          const SectionHeader('Conversations', subtitle: 'Role-play real moments — pick or say your reply'),
          for (final s in roleplayScenarios)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
              child: MozhiCard(
                onTap: () => context.push('/speak/roleplay/${s.id}'),
                child: Row(
                  children: [
                    Text(s.emoji, style: AppTypography.ui(size: 26)),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.title, style: AppTypography.ui(weight: FontWeight.w700)),
                          Text(s.blurb, style: AppTypography.ui(size: 12, color: AppColors.ink3)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.ink3),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
