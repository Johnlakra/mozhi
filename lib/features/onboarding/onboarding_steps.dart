import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/pack_repository.dart';
import '../../data/repositories/settings_store.dart';
import '../packs/packs_providers.dart';
import 'onboarding_frame.dart';
import 'onboarding_providers.dart';

/// 03 · Choose language — Malayalam is ready; other packs download later.
class ChooseLanguageScreen extends ConsumerStatefulWidget {
  const ChooseLanguageScreen({super.key});

  @override
  ConsumerState<ChooseLanguageScreen> createState() => _ChooseLanguageScreenState();
}

class _ChooseLanguageScreenState extends ConsumerState<ChooseLanguageScreen> {
  /// A pack the learner tapped that isn't on the device yet.
  String? _later;

  @override
  Widget build(BuildContext context) {
    final chosen = ref.watch(onboardingProvider.select((d) => d.packId));
    final listings = ref.watch(storeListingsProvider);
    return OnboardingFrame(
      step: 1,
      actionLabel: 'Continue',
      onAction: () => context.push('/onboarding/why'),
      child: ListView(
        padding: const EdgeInsets.all(AppSpace.xl - 4),
        children: [
          Text('What do you want to learn?', style: AppTypography.display(size: 26)),
          Text('Start now — you can add more languages any time.', style: AppTypography.ui(color: AppColors.ink2)),
          const SizedBox(height: AppSpace.lg),
          for (final p in listings)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
              child: _LanguageTile(
                listing: p,
                selected: chosen == p.id,
                onTap: () =>
                    setState(() => _later = ref.read(onboardingProvider.notifier).choosePack(p) ? null : p.name),
              ),
            ),
          if (_later != null)
            MozhiCard(
              color: AppColors.lavenderWash,
              borderColor: AppColors.purpleLine,
              child: Text(
                '$_later is on its way! Start with Malayalam now and grab $_later later from Languages.',
                style: AppTypography.ui(size: 12.5, color: AppColors.purpleDeep),
              ),
            ),
        ],
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.listing, required this.selected, required this.onTap});
  final PackListing listing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ready = listing.isBundled;
    return MozhiCard(
      onTap: onTap,
      borderColor: selected ? AppColors.orange : null,
      color: selected ? AppColors.orangeTint : null,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: ready ? AppColors.warmGradient : null,
              color: ready ? null : AppColors.lavender,
              borderRadius: BorderRadius.circular(AppRadii.sm),
            ),
            child: ScriptText(listing.glyph, size: 22, color: ready ? AppColors.onAccent : AppColors.purpleDeep),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpace.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(listing.name, style: AppTypography.ui(size: 15, weight: FontWeight.w700)),
                    if (ready) const MozhiPill('Featured', variant: MozhiPillVariant.primary),
                  ],
                ),
                Text(
                  ready
                      ? 'Ready · ${listing.words} cards'
                      : listing.isDownloadable
                      ? 'Get it later from Languages · ${listing.sizeLabel}'
                      : 'Coming soon',
                  style: AppTypography.ui(size: 12, color: AppColors.ink3),
                ),
              ],
            ),
          ),
          Icon(
            ready ? (selected ? Icons.radio_button_checked : Icons.radio_button_off) : Icons.download_rounded,
            color: ready ? AppColors.orange : AppColors.ink3,
          ),
        ],
      ),
    );
  }
}

/// 04 · Why + interests — tunes which words surface first.
class WhyScreen extends ConsumerWidget {
  const WhyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);
    return OnboardingFrame(
      step: 2,
      actionLabel: 'Continue',
      onAction: () => context.push('/onboarding/goal'),
      child: ListView(
        padding: const EdgeInsets.all(AppSpace.xl - 4),
        children: [
          Text('Why are you learning?', style: AppTypography.display(size: 26)),
          Text("We'll teach the words you'll actually use.", style: AppTypography.ui(color: AppColors.ink2)),
          const SizedBox(height: AppSpace.md + 2),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpace.sm + 2,
            crossAxisSpacing: AppSpace.sm + 2,
            childAspectRatio: 1.6,
            children: [
              for (final MapEntry(key: id, value: (emoji, label)) in onboardingReasons.entries)
                MozhiCard(
                  onTap: () => notifier.setReason(id),
                  borderColor: draft.reason == id ? AppColors.orange : null,
                  color: draft.reason == id ? AppColors.orangeTint : null,
                  padding: const EdgeInsets.all(AppSpace.sm),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(emoji, style: AppTypography.ui(size: 24)),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppTypography.ui(size: 12.5, weight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg + 2),
          Text('Pick what you love', style: AppTypography.display(size: 20)),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final MapEntry(key: id, value: (emoji, label)) in onboardingInterests.entries)
                MozhiChip(
                  label: label,
                  emoji: emoji,
                  selected: draft.interests.contains(id),
                  onTap: () => notifier.toggleInterest(id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 05 · Daily goal — minutes framed as words per day. Changeable any time.
class GoalScreen extends ConsumerWidget {
  const GoalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(onboardingProvider.select((d) => d.goal));
    return OnboardingFrame(
      step: 3,
      actionLabel: 'Start learning',
      onAction: () async {
        await ref.read(onboardingProvider.notifier).finish();
        if (context.mounted) context.go('/home');
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpace.xl - 4),
        children: [
          Text('A gentle daily goal', style: AppTypography.display(size: 26)),
          Text('You can change this any time.', style: AppTypography.ui(color: AppColors.ink2)),
          const SizedBox(height: AppSpace.lg),
          for (final g in DailyGoal.values)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
              child: GoalOption(
                goal: g,
                selected: goal == g,
                onTap: () => ref.read(onboardingProvider.notifier).setGoal(g),
              ),
            ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              const KiliMascot(size: 52),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  'Missing a day is fine. Kili keeps your words safe and brings them back when you need them.',
                  style: AppTypography.ui(size: 12.5, color: AppColors.ink2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One selectable daily-goal row (also used by Profile → Daily goal).
class GoalOption extends StatelessWidget {
  const GoalOption({super.key, required this.goal, required this.selected, required this.onTap});
  final DailyGoal goal;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MozhiCard(
    onTap: onTap,
    borderColor: selected ? AppColors.teal : null,
    color: selected ? AppColors.tealTint : null,
    child: Row(
      children: [
        Text(goal.emoji, style: AppTypography.ui(size: 26)),
        const SizedBox(width: AppSpace.md + 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(goal.label, style: AppTypography.ui(size: 15, weight: FontWeight.w700)),
              Text(goal.blurb, style: AppTypography.ui(size: 12, color: AppColors.ink3)),
            ],
          ),
        ),
        if (goal == DailyGoal.regular) const MozhiPill('Popular', bg: AppColors.mint, fg: AppColors.tealDeep),
      ],
    ),
  );
}
