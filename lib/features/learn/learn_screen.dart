import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'learn_providers.dart';

/// 09 · Topic browser — an open map, no gatekeepers. Jump into any topic;
/// grammar is visible but flagged OPTIONAL.
class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(topicGroupsProvider);
    final pack = ref.watch(activePackProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Learn')),
      body: switch ((groups, pack)) {
        (final g?, _) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
          children: [
            Row(
              children: [
                Expanded(
                  child: GradientCard(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    onTap: () => context.push('/review'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('🧠', style: AppTypography.ui(size: 22)),
                        Text(
                          "Today's mix",
                          style: AppTypography.ui(weight: FontWeight.w700, color: AppColors.onAccent),
                        ),
                        Text(
                          'Due words + new ones',
                          style: AppTypography.ui(size: 11.5, color: AppColors.onAccentMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: GradientCard(
                    gradient: AppColors.dreamGradient,
                    padding: const EdgeInsets.all(AppSpace.lg),
                    onTap: () => context.push('/learn/script'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ScriptText('അ', size: 22, color: AppColors.onAccent),
                        Text(
                          'Read & trace',
                          style: AppTypography.ui(weight: FontWeight.w700, color: AppColors.onAccent),
                        ),
                        Text('Learn the letters', style: AppTypography.ui(size: 11.5, color: AppColors.onAccentMuted)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg + 2),
            for (final group in g) ...[
              SectionLabel(group.title),
              for (final t in group.topics)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
                  child: TopicTile(topic: t),
                ),
              const SizedBox(height: AppSpace.sm),
            ],
          ],
        ),
        (_, AsyncError()) => const _PackTrouble(),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// One topic row: tap to practise, "Quiz" to test yourself. Never locked.
class TopicTile extends StatelessWidget {
  const TopicTile({super.key, required this.topic});
  final TopicSummary topic;

  @override
  Widget build(BuildContext context) {
    final cat = Uri.encodeComponent(topic.category);
    return MozhiCard(
      onTap: () => context.push('/review?cat=$cat'),
      color: topic.optional ? AppColors.lavenderWash : null,
      child: Row(
        children: [
          Text(topic.emoji, style: AppTypography.ui(size: 24)),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpace.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(topic.label, style: AppTypography.ui(weight: FontWeight.w700)),
                    if (topic.optional) const MozhiPill('OPTIONAL'),
                  ],
                ),
                const SizedBox(height: 6),
                if (topic.optional)
                  Text(
                    'Patterns make sense once you can talk',
                    style: AppTypography.ui(size: 11.5, color: AppColors.ink3),
                  )
                else
                  MozhiBar(value: topic.ratio),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm + 2),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${topic.known}/${topic.total}', style: AppTypography.ui(size: 12, color: AppColors.ink3)),
              if (!topic.optional && topic.total >= 3) ...[
                const SizedBox(height: AppSpace.xs),
                MozhiPill('Quiz', variant: MozhiPillVariant.ghost, onTap: () => context.push('/quiz?cat=$cat')),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PackTrouble extends StatelessWidget {
  const _PackTrouble();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const KiliMascot(size: 100),
          const SizedBox(height: AppSpace.md),
          Text(
            "Kili couldn't open this language pack. Try another one from Languages.",
            textAlign: TextAlign.center,
            style: AppTypography.ui(color: AppColors.ink2),
          ),
          const SizedBox(height: AppSpace.md),
          MozhiButton(label: 'Open Languages', expand: false, onPressed: () => context.push('/packs')),
        ],
      ),
    ),
  );
}
