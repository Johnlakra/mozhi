import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/srs/fsrs.dart';

/// Milestone map (real abilities, soft-locked) + progress stats.
class GrowScreen extends ConsumerWidget {
  const GrowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final milestones = ref.watch(milestonesProvider);
    final learning = ref.watch(learningProvider);
    final pack = ref.watch(activePackProvider).valueOrNull;
    final now = DateTime.now();
    final dueToday = learning.states.values.where((s) => !s.isNew && s.isDue(now)).length;
    final reviewed = learning.states.values.where((s) => s.phase == CardPhase.review).length;
    final lapses = learning.states.values.fold<int>(0, (a, s) => a + s.lapses);
    final reps = learning.states.values.fold<int>(0, (a, s) => a + s.reps);
    final retention = reps == 0 ? 1.0 : 1 - lapses / reps;

    return Scaffold(
      appBar: AppBar(title: const Text('Your journey')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              _Tile('${(retention * 100).round()}%', 'retention', AppColors.tealDeep),
              const SizedBox(width: 10),
              _Tile('$dueToday', 'due now', AppColors.orangeDeep),
              const SizedBox(width: 10),
              _Tile('🔥${learning.streak}', 'day streak', AppColors.coral),
            ],
          ),
          const SizedBox(height: 22),
          const SectionLabel('Real-world abilities'),
          for (var i = 0; i < milestones.length; i++) ...[
            _MilestoneRow(m: milestones[i], previousDone: i == 0 || milestones[i - 1].done),
            if (i < milestones.length - 1)
              Padding(
                padding: const EdgeInsets.only(left: 21),
                child: Container(width: 2, height: 16, color: AppColors.line),
              ),
          ],
          const SizedBox(height: 22),
          const SectionLabel('Mastery by topic'),
          if (pack != null)
            MozhiCard(
              child: Column(
                children: [
                  for (final cat in pack.categories.where((c) => c != 'Grammar').take(10))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          SizedBox(width: 92, child: Text(cat, style: AppTypography.ui(size: 12.5))),
                          Expanded(
                            child: MozhiBar(
                              value: pack.inCategory(cat).isEmpty
                                  ? 0
                                  : learning.knownCount(pack.inCategory(cat)) / pack.inCategory(cat).length,
                              gradient: AppColors.growGradient,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Text(
            '$reviewed cards in long-term memory · ${learning.xp} XP',
            textAlign: TextAlign.center,
            style: AppTypography.ui(size: 12, color: AppColors.ink3),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.value, this.label, this.color);
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MozhiCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Text(value, style: AppTypography.display(size: 24, color: color)),
          Text(label, style: AppTypography.ui(size: 11, color: AppColors.ink3)),
        ],
      ),
    ),
  );
}

class _MilestoneRow extends StatelessWidget {
  const _MilestoneRow({required this.m, required this.previousDone});
  final MilestoneProgress m;
  final bool previousDone;

  @override
  Widget build(BuildContext context) {
    final active = !m.done && (previousDone || m.known > 0);
    return InkWell(
      // soft lock: always jumpable
      onTap: () => context.push('/review?tag=${Uri.encodeComponent(m.milestone.tag)}'),
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Opacity(
        opacity: m.done || active ? 1 : 0.65,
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
                ),
                child: m.done
                    ? const Icon(Icons.check_rounded, color: AppColors.onAccent)
                    : Text(m.milestone.emoji, style: const TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.milestone.title, style: AppTypography.ui(weight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    m.done
                        ? Text('You can do this!', style: AppTypography.ui(size: 11.5, color: AppColors.ok))
                        : MozhiBar(value: m.ratio, height: 6),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text('${m.known}/${m.total}', style: AppTypography.ui(size: 12, color: AppColors.ink3)),
            ],
          ),
        ),
      ),
    );
  }
}
