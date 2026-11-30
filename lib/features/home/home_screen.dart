import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/kili_mascot.dart';
import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Suprabhātam,'; // good morning
    return 'Namaskāram,';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final learning = ref.watch(learningProvider);
    final pack = ref.watch(activePackProvider);
    final milestones = ref.watch(milestonesProvider);
    final goal = settings.goal.newWords;
    final todayRatio = (learning.today / goal).clamp(0.0, 1.0);
    final pending = milestones.where((m) => !m.done).toList();
    final next = pending.isEmpty ? null : pending.first;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_greeting(), style: AppTypography.ui(size: 13, color: AppColors.ink3)),
                      Text('${settings.name} 👋', style: AppTypography.display(size: 26)),
                    ],
                  ),
                ),
                const KiliMascot(size: 56),
              ],
            ),
            const SizedBox(height: 16),

            // streak + goal hero
            MozhiCard(
              gradient: AppColors.warmGradient,
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  ProgressRing(
                    value: todayRatio,
                    size: 78,
                    color: Colors.white,
                    center: Text(
                      '${learning.today.clamp(0, 999)}/$goal',
                      style: AppTypography.display(size: 18, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '🔥 ${learning.streak}-day streak',
                          style: AppTypography.ui(size: 16, weight: FontWeight.w700, color: Colors.white),
                        ),
                        Text(
                          todayRatio >= 1
                              ? "Today's goal done. Kollam!"
                              : '${(goal - learning.today).clamp(0, goal)} more to hit today\'s goal',
                          style: AppTypography.ui(size: 12.5, color: Colors.white.withValues(alpha: 0.92)),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.orangeDeep,
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                          ),
                          onPressed: () => context.push('/review'),
                          child: const Text('Continue →'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08),
            const SizedBox(height: 18),

            if (next != null) ...[
              const SectionLabel('Next milestone'),
              MozhiCard(
                onTap: () => context.go('/grow'),
                child: Row(
                  children: [
                    Text(next.milestone.emoji, style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(next.milestone.title, style: AppTypography.ui(weight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          MozhiBar(value: next.ratio),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${next.known}/${next.total}',
                      style: AppTypography.ui(size: 12, weight: FontWeight.w700, color: AppColors.orangeDeep),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],

            // bento
            Row(
              children: [
                Expanded(
                  child: MozhiCard(
                    color: AppColors.lavender,
                    borderColor: const Color(0xFFE3D8F0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WORDS KNOWN',
                          style: AppTypography.ui(size: 10.5, weight: FontWeight.w700, color: AppColors.purpleDeep),
                        ),
                        pack.when(
                          data: (p) => Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${learning.knownCount(p.cards)}',
                                  style: AppTypography.display(size: 30),
                                ),
                                TextSpan(
                                  text: ' / ${p.cards.length}',
                                  style: AppTypography.ui(size: 13, color: AppColors.ink3),
                                ),
                              ],
                            ),
                          ),
                          loading: () => const SizedBox(height: 34),
                          error: (_, _) => const Text('—'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MozhiCard(
                    color: AppColors.mint,
                    borderColor: const Color(0xFFBFE0D6),
                    onTap: () => context.go('/speak'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SPEAK TODAY',
                          style: AppTypography.ui(size: 10.5, weight: FontWeight.w700, color: AppColors.tealDeep),
                        ),
                        const SizedBox(height: 4),
                        Text('Say 5 phrases', style: AppTypography.ui(weight: FontWeight.w700)),
                        const SizedBox(height: 6),
                        const Pill('Start 🎤', bg: AppColors.teal, fg: Colors.white),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const SectionLabel('Quick start'),
            Row(
              children: [
                Expanded(
                  child: _Quick(emoji: '🔤', label: 'Read the script', onTap: () => context.push('/review?cat=Vowel')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Quick(emoji: '👋', label: 'Greetings', onTap: () => context.push('/review?cat=Greeting')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Quick(emoji: '🔢', label: 'Numbers', onTap: () => context.push('/review?cat=Number')),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '✨ ${learning.xp} XP earned',
              textAlign: TextAlign.center,
              style: AppTypography.ui(size: 12, color: AppColors.ink3),
            ),
          ],
        ),
      ),
    );
  }
}

class _Quick extends StatelessWidget {
  const _Quick({required this.emoji, required this.label, required this.onTap});
  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MozhiCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    child: Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.ui(size: 11.5, weight: FontWeight.w600),
        ),
      ],
    ),
  );
}
