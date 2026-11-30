import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'grow_providers.dart';

/// 18 · Progress & stats — retention, due count, 7-day forecast, topic
/// mastery and a streak heatmap. Drawn with plain widgets (no chart lib).
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);
    final activity = ref.watch(activityByDayProvider);
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: stats == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
              children: [
                TileGrid(
                  children: [
                    StatTile(
                      value: stats.retention == null ? '–' : '${(stats.retention! * 100).round()}%',
                      label: 'remembered',
                      icon: Icons.psychology_rounded,
                      tint: AppColors.teal,
                    ),
                    StatTile(
                      value: '${stats.dueNow}',
                      label: 'due now',
                      icon: Icons.schedule_rounded,
                      onTap: stats.dueNow == 0 ? null : () => context.push('/review'),
                    ),
                    StatTile(
                      value: '${stats.known}',
                      label: 'of ${stats.totalCards} known',
                      icon: Icons.auto_stories_rounded,
                      tint: AppColors.purple,
                    ),
                    StatTile(
                      value: '${stats.streak}',
                      label: 'day streak',
                      icon: Icons.local_fire_department_rounded,
                      tint: AppColors.coral,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xl - 2),
                const SectionHeader('Coming up', subtitle: 'Reviews due over the next 7 days'),
                MozhiCard(
                  child: _Forecast(counts: stats.forecast, today: now),
                ),
                const SizedBox(height: AppSpace.xl - 2),
                const SectionHeader('Practice heatmap', subtitle: 'The last 12 weeks'),
                MozhiCard(
                  child: _Heatmap(activity: activity, today: now),
                ),
                const SizedBox(height: AppSpace.xl - 2),
                const SectionHeader('Mastery by topic'),
                MozhiCard(
                  child: Column(
                    children: [
                      for (final t in stats.topics)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 120,
                                child: Text(t.label, style: AppTypography.ui(size: 12.5), maxLines: 1),
                              ),
                              Expanded(
                                child: MozhiBar(value: t.ratio, gradient: AppColors.growGradient),
                              ),
                              SizedBox(
                                width: 44,
                                child: Text(
                                  '${t.known}/${t.total}',
                                  textAlign: TextAlign.end,
                                  style: AppTypography.ui(size: 11, color: AppColors.ink3),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.md + 2),
                Text(
                  '${stats.totalReviews} answers so far · ${stats.learning} settling in · ${stats.xp} XP',
                  textAlign: TextAlign.center,
                  style: AppTypography.ui(size: 12, color: AppColors.ink3),
                ),
              ],
            ),
    );
  }
}

class _Forecast extends StatelessWidget {
  const _Forecast({required this.counts, required this.today});
  final List<int> counts;
  final DateTime today;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final peak = counts.fold<int>(1, (a, b) => b > a ? b : a);
    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < counts.length; i++)
            Expanded(
              child: Semantics(
                label: '${i == 0 ? 'Today' : _days[today.add(Duration(days: i)).weekday - 1]}: ${counts[i]} due',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${counts[i]}', style: AppTypography.ui(size: 10.5, color: AppColors.ink3)),
                      const SizedBox(height: 2),
                      Container(
                        height: 4 + 64 * counts[i] / peak,
                        decoration: BoxDecoration(
                          gradient: i == 0 ? AppColors.warmGradient : AppColors.dreamGradient,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        i == 0 ? 'Today' : _days[today.add(Duration(days: i)).weekday - 1],
                        style: AppTypography.ui(size: 10, color: AppColors.ink3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.activity, required this.today});
  final Map<DateTime, int> activity;
  final DateTime today;

  static const weeks = 12;

  Color _shade(int n) => switch (n) {
    0 => AppColors.sand,
    < 5 => AppColors.peach,
    < 15 => AppColors.orange,
    _ => AppColors.orangeDeep,
  };

  @override
  Widget build(BuildContext context) {
    final day = DateTime(today.year, today.month, today.day);
    // Columns are weeks (Mon..Sun), the last column holds today.
    final start = day.subtract(Duration(days: (weeks - 1) * 7 + day.weekday - 1));
    final total = activity.entries.where((e) => !e.key.isBefore(start)).fold<int>(0, (a, e) => a + e.value);
    return Semantics(
      label: '$total answers in the last $weeks weeks',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, c) {
          final cell = (c.maxWidth - (weeks - 1) * 4) / weeks;
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var w = 0; w < weeks; w++)
                Column(
                  children: [
                    for (var d = 0; d < 7; d++)
                      () {
                        final date = start.add(Duration(days: w * 7 + d));
                        final future = date.isAfter(day);
                        return Container(
                          width: cell,
                          height: cell.clamp(8.0, 18.0),
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: future ? AppColors.paper : _shade(activity[date] ?? 0),
                            borderRadius: BorderRadius.circular(4),
                            border: date == day ? Border.all(color: AppColors.plum, width: 1.2) : null,
                          ),
                        );
                      }(),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
