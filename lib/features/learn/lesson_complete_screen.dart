import 'package:confetti/confetti.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';
import 'learn_providers.dart';

/// 13 · Lesson complete — celebrates a real ability (the milestone these
/// words belong to), plus XP, words, streak and confetti.
class LessonCompleteScreen extends ConsumerStatefulWidget {
  const LessonCompleteScreen({super.key});

  @override
  ConsumerState<LessonCompleteScreen> createState() => _LessonCompleteScreenState();
}

class _LessonCompleteScreenState extends ConsumerState<LessonCompleteScreen> {
  late final ConfettiController _confetti = ConfettiController(duration: const Duration(seconds: 2));

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !AppMotion.reduced(context)) _confetti.play();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(lessonResultProvider) ?? const LessonResult();
    final celebration = ref.watch(celebrationProvider);
    final streak = ref.watch(learningProvider.select((l) => l.streak));
    final milestone = celebration.milestone;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.calmGradient),
        child: SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                  colors: const [AppColors.orange, AppColors.coral, AppColors.purple, AppColors.teal, AppColors.yellow],
                ),
              ),
              ListView(
                padding: const EdgeInsets.all(AppSpace.xl),
                children: [
                  const SizedBox(height: AppSpace.lg),
                  const Center(child: KiliMascot(size: 140, mood: KiliMood.celebrate)).popIn(context),
                  const SizedBox(height: AppSpace.lg),
                  Text('കൊള്ളാം! Kollam!', textAlign: TextAlign.center, style: AppTypography.display(size: 32)),
                  const SizedBox(height: 6),
                  Text(
                    celebration.headline,
                    textAlign: TextAlign.center,
                    style: AppTypography.ui(size: 15, weight: FontWeight.w600, color: AppColors.ink2),
                  ),
                  if (result.newWords > 0)
                    Text(
                      'You met ${result.newWords} new ${result.newWords == 1 ? 'word' : 'words'}.',
                      textAlign: TextAlign.center,
                      style: AppTypography.ui(color: AppColors.ink3),
                    ),
                  const SizedBox(height: AppSpace.xl - 2),
                  if (milestone != null) ...[
                    MozhiCard(
                      onTap: () => context.go('/grow'),
                      child: Row(
                        children: [
                          Text(milestone.milestone.emoji, style: AppTypography.ui(size: 26)),
                          const SizedBox(width: AppSpace.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(milestone.milestone.title, style: AppTypography.ui(weight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                MozhiBar(value: milestone.ratio, gradient: AppColors.growGradient),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm + 2),
                          Text(
                            '${(milestone.ratio * 100).round()}%',
                            style: AppTypography.ui(size: 12, weight: FontWeight.w700, color: AppColors.tealDeep),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.md),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: StatTile(value: '+${result.xpGained}', label: 'XP', icon: Icons.auto_awesome_rounded),
                      ),
                      const SizedBox(width: AppSpace.sm + 2),
                      Expanded(
                        child: StatTile(
                          value: '${(result.accuracy * 100).round()}%',
                          label: 'understood',
                          icon: Icons.thumb_up_alt_rounded,
                          tint: AppColors.teal,
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm + 2),
                      Expanded(
                        child: StatTile(
                          value: '$streak',
                          label: streak == 1 ? 'day streak' : 'days streak',
                          icon: Icons.local_fire_department_rounded,
                          tint: AppColors.coral,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  MozhiButton(label: 'Continue', onPressed: () => context.go('/home')),
                  const SizedBox(height: AppSpace.sm),
                  MozhiButton.ghost(
                    label: 'Say them out loud',
                    icon: Icons.record_voice_over_rounded,
                    onPressed: () => context.go('/speak'),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  TextButton(onPressed: () => context.go('/learn'), child: const Text('Pick another topic')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
