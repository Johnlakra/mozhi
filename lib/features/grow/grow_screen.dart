import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'grow_providers.dart';

/// 17 · Milestone map — real abilities, soft-locked: later stops look
/// quieter but every one is jumpable.
class GrowScreen extends ConsumerWidget {
  const GrowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestones = ref.watch(milestonesProvider);
    final stats = ref.watch(statsProvider);
    final achievements = ref.watch(achievementsProvider);
    final done = milestones.where((m) => m.done).length;
    final unlocked = achievements.where((a) => a.unlocked).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Your journey')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
        children: [
          GradientCard(
            gradient: AppColors.growGradient,
            decoration: const KiliMascot(size: 70, mood: KiliMood.happy, animated: false),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$done of ${milestones.length} abilities unlocked',
                  style: AppTypography.display(size: 22, color: AppColors.onAccent),
                ),
                Text(
                  'Jump to any stop — the path is a suggestion, not a gate.',
                  style: AppTypography.ui(size: 12.5, color: AppColors.onAccent),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  value: stats == null ? '–' : '${stats.known}',
                  label: 'words known · stats',
                  icon: Icons.insights_rounded,
                  tint: AppColors.teal,
                  onTap: () => context.push('/grow/stats'),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: StatTile(
                  value: '$unlocked/${achievements.length}',
                  label: 'badges · see all',
                  icon: Icons.emoji_events_rounded,
                  tint: AppColors.yellow,
                  onTap: () => context.push('/grow/achievements'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl - 2),
          const SectionLabel('Real-world abilities'),
          for (var i = 0; i < milestones.length; i++) ...[
            _MilestoneStop(m: milestones[i], previousDone: i == 0 || milestones[i - 1].done),
            if (i < milestones.length - 1)
              Padding(
                padding: const EdgeInsets.only(left: 21),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 2,
                    height: AppSpace.lg,
                    child: ColoredBox(color: milestones[i].done ? AppColors.ok : AppColors.line),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _MilestoneStop extends StatelessWidget {
  const _MilestoneStop({required this.m, required this.previousDone});
  final MilestoneProgress m;
  final bool previousDone;

  @override
  Widget build(BuildContext context) {
    final active = !m.done && (previousDone || m.known > 0);
    return Semantics(
      button: true,
      label: '${m.milestone.title}, ${m.known} of ${m.total} words${m.done ? ', done' : ''}',
      excludeSemantics: true,
      child: InkWell(
        // Soft lock: always jumpable.
        onTap: () => context.push('/review?tag=${Uri.encodeComponent(m.milestone.tag)}'),
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Opacity(
          opacity: m.done || active ? 1 : 0.7,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: m.done ? AppColors.ok : (active ? null : AppColors.lavender),
                    gradient: active ? AppColors.warmGradient : null,
                    boxShadow: active ? AppShadows.glow : null,
                  ),
                  child: m.done
                      ? const Icon(Icons.check_rounded, color: AppColors.onAccent)
                      : Text(m.milestone.emoji, style: AppTypography.ui(size: 20)),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.milestone.title, style: AppTypography.ui(weight: FontWeight.w700)),
                      const SizedBox(height: AppSpace.xs),
                      if (m.done)
                        Text('You can do this!', style: AppTypography.ui(size: 11.5, color: AppColors.ok))
                      else ...[
                        MozhiBar(value: m.ratio, height: 6),
                        if (!active)
                          Text('Jump in any time', style: AppTypography.ui(size: 10.5, color: AppColors.ink3)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm + 2),
                Text('${m.known}/${m.total}', style: AppTypography.ui(size: 12, color: AppColors.ink3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
