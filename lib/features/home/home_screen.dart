import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../packs/language_switcher.dart';
import 'home_providers.dart';

/// 07 · Dashboard — streak + goal ring, next milestone, words known,
/// "Speak today", week bento. Every tile is a shortcut; nothing is locked.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(dashboardProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.md, AppSpace.xl - 4, AppSpace.xl),
          children: [
            _Header(d: d),
            const SizedBox(height: AppSpace.lg),
            _GoalHero(d: d).fadeSlideIn(context, duration: 350.ms, slide: 0.08),
            const SizedBox(height: AppSpace.lg + 2),
            if (d.next case final next?) ...[
              SectionHeader('Next milestone', actionLabel: 'Map', onAction: () => context.go('/grow')),
              MozhiCard(
                onTap: () => context.push('/review?tag=${Uri.encodeComponent(next.milestone.tag)}'),
                child: Row(
                  children: [
                    Text(next.milestone.emoji, style: AppTypography.ui(size: 26)),
                    const SizedBox(width: AppSpace.md),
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
                    const SizedBox(width: AppSpace.sm + 2),
                    Text(
                      '${next.known}/${next.total}',
                      style: AppTypography.ui(size: 12, weight: FontWeight.w700, color: AppColors.orangeDeep),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.lg + 2),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: StatTile(
                    value: d.wordsKnown == null ? '–' : '${d.wordsKnown}',
                    label: d.totalWords == null ? 'words known' : 'of ${d.totalWords} words known',
                    icon: Icons.auto_stories_rounded,
                    tint: AppColors.purple,
                    background: AppColors.lavenderWash,
                    onTap: () => context.push('/grow/stats'),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(child: _SpeakToday(onTap: () => context.go('/speak'))),
              ],
            ),
            const SizedBox(height: AppSpace.lg + 2),
            const SectionHeader('This week'),
            _WeekBento(week: d.week),
            const SizedBox(height: AppSpace.lg + 2),
            const SectionHeader('Quick start'),
            Row(
              children: [
                Expanded(
                  child: _Quick(emoji: '✍️', label: 'Read & trace', onTap: () => context.push('/learn/script')),
                ),
                const SizedBox(width: AppSpace.sm + 2),
                Expanded(
                  child: _Quick(emoji: '👋', label: 'Greetings', onTap: () => context.push('/review?cat=Greeting')),
                ),
                const SizedBox(width: AppSpace.sm + 2),
                Expanded(
                  child: _Quick(emoji: '🧩', label: 'Quick quiz', onTap: () => context.push('/quiz?cat=Greeting')),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              '✨ ${d.xp} XP earned',
              textAlign: TextAlign.center,
              style: AppTypography.ui(size: 12, color: AppColors.ink3),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.d});
  final Dashboard d;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(d.greeting, style: AppTypography.ui(size: 13, color: AppColors.ink3)),
            Text('${d.name} 👋', style: AppTypography.display(size: 26)),
          ],
        ),
      ),
      const LanguageSwitchChip(),
      const SizedBox(width: AppSpace.xs),
      StreakBadge(days: d.streak, activeToday: d.activeToday, compact: true),
      IconButton(
        tooltip: 'Notifications',
        icon: const Icon(Icons.notifications_none_rounded, color: AppColors.ink2),
        onPressed: () => context.push('/home/notifications'),
      ),
    ],
  );
}

class _GoalHero extends StatelessWidget {
  const _GoalHero({required this.d});
  final Dashboard d;

  @override
  Widget build(BuildContext context) => GradientCard(
    onTap: () => context.push('/review'),
    // Kili reacts to today's progress: resting → happy → celebrating.
    decoration: KiliMascot(size: 74, mood: KiliMood.forProgress(d.goalRatio)),
    child: Row(
      children: [
        ProgressRing(
          value: d.goalRatio,
          size: 78,
          color: AppColors.onAccent,
          semanticsLabel: "Today's goal",
          center: Text(
            '${d.today.clamp(0, 999)}/${d.goal}',
            style: AppTypography.display(size: 18, color: AppColors.onAccent),
          ),
        ),
        const SizedBox(width: AppSpace.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                d.streak == 0 ? 'Start your streak today' : '🔥 ${d.streak}-day streak',
                style: AppTypography.ui(size: 16, weight: FontWeight.w700, color: AppColors.onAccent),
              ),
              Text(d.goalLine, style: AppTypography.ui(size: 12.5, color: AppColors.onAccent)),
              if (d.dueNow > 0)
                Text('${d.dueNow} ready to review', style: AppTypography.ui(size: 12, color: AppColors.onAccentMuted)),
              const SizedBox(height: AppSpace.sm + 2),
              const MozhiPill('Continue →', variant: MozhiPillVariant.ghost, fg: AppColors.orangeDeep),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SpeakToday extends StatelessWidget {
  const _SpeakToday({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MozhiCard(
    color: AppColors.mint,
    borderColor: AppColors.tealLine,
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SPEAK TODAY',
          style: AppTypography.ui(size: 10.5, weight: FontWeight.w700, color: AppColors.tealDeep),
        ),
        const SizedBox(height: AppSpace.xs),
        Text('Say 5 phrases', style: AppTypography.ui(weight: FontWeight.w700)),
        const SizedBox(height: 6),
        const MozhiPill('Start', bg: AppColors.tealDeep, fg: AppColors.onAccent, icon: Icons.record_voice_over_rounded),
      ],
    ),
  );
}

class _WeekBento extends StatelessWidget {
  const _WeekBento({required this.week});
  final List<DayActivity> week;

  @override
  Widget build(BuildContext context) => MozhiCard(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: 14),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final day in week)
          Semantics(
            label: '${day.isToday ? 'Today' : day.label}: ${day.count} practised',
            excludeSemantics: true,
            child: Column(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: day.active ? AppColors.sunGradient : null,
                    color: day.active ? null : AppColors.sand,
                    border: day.isToday ? Border.all(color: AppColors.orange, width: 2) : null,
                  ),
                  child: day.active
                      ? const Icon(Icons.local_fire_department_rounded, size: 18, color: AppColors.onAccent)
                      : null,
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  day.label,
                  style: AppTypography.ui(
                    size: 11,
                    weight: day.isToday ? FontWeight.w800 : FontWeight.w500,
                    color: day.isToday ? AppColors.orangeDeep : AppColors.ink3,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _Quick extends StatelessWidget {
  const _Quick({required this.emoji, required this.label, required this.onTap});
  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MozhiCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: AppSpace.sm),
    child: Column(
      children: [
        Text(emoji, style: AppTypography.ui(size: 22)),
        const SizedBox(height: AppSpace.xs),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.ui(size: 11.5, weight: FontWeight.w600),
        ),
      ],
    ),
  );
}
