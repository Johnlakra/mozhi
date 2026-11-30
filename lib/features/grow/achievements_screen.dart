import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'grow_providers.dart';

/// 19 · Achievements & streak. Badges come from real progress.
class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievements = ref.watch(achievementsProvider);
    final learning = ref.watch(learningProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
        children: [
          GradientCard(
            gradient: AppColors.sunGradient,
            child: Row(
              children: [
                StreakBadge(days: learning.streak, activeToday: learning.today > 0),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Text(
                    learning.streak == 0
                        ? 'Practise today to light your first flame.'
                        : learning.today > 0
                        ? "You've practised today. Kollam!"
                        : 'One card today keeps the flame going.',
                    style: AppTypography.ui(weight: FontWeight.w600, color: AppColors.onAccent),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          TileGrid(children: [for (final a in achievements) _Badge(a: a)]),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.a});
  final Achievement a;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${a.title}: ${a.unlocked ? 'unlocked' : '${a.current} of ${a.target}'}',
    excludeSemantics: true,
    child: MozhiCard(
      color: a.unlocked ? AppColors.orangeTint : null,
      borderColor: a.unlocked ? AppColors.peach : null,
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: a.unlocked ? 1 : 0.45,
            child: Text(a.emoji, style: AppTypography.ui(size: 34)),
          ),
          const SizedBox(height: 6),
          Text(
            a.title,
            textAlign: TextAlign.center,
            style: AppTypography.ui(weight: FontWeight.w700),
          ),
          Text(
            a.blurb,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: AppTypography.ui(size: 11, color: AppColors.ink3),
          ),
          const SizedBox(height: AppSpace.sm),
          if (a.unlocked)
            const MozhiPill('Unlocked', bg: AppColors.mint, fg: AppColors.tealDeep)
          else
            MozhiBar(value: a.progress, height: 6),
        ],
      ),
    ),
  );
}
