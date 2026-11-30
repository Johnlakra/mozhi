import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/settings_store.dart';
import '../onboarding/onboarding_steps.dart' show GoalOption;
import 'voice_settings_screen.dart' show engineLabel;

const _baseLangNames = {'en': 'English', 'hi': 'हिंदी', 'pa': 'ਪੰਜਾਬੀ'};

/// 23 · Profile & settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final l = ref.watch(learningProvider);
    final pack = ref.watch(activePackProvider).valueOrNull;
    final update = ref.read(settingsProvider.notifier).update;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.lg, AppSpace.xl - 4, AppSpace.xl),
          children: [
            const Center(child: KiliMascot(size: 90, mood: KiliMood.happy)),
            const SizedBox(height: 6),
            Center(
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.sm),
                onTap: () => _editName(context, s.name, (v) => update((x) => x.copyWith(name: v))),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s.name, style: AppTypography.display(size: 24)),
                      const SizedBox(width: 6),
                      const Icon(Icons.edit_rounded, size: 16, color: AppColors.ink3),
                    ],
                  ),
                ),
              ),
            ),
            Center(
              child: Text(
                'Learning ${pack?.meta.name ?? '…'}',
                style: AppTypography.ui(size: 12.5, color: AppColors.ink3),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            Center(
              child: StreakBadge(days: l.streak, activeToday: l.today > 0),
            ),
            const SizedBox(height: AppSpace.lg + 2),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    value: '${pack == null ? 0 : l.knownCount(pack.cards)}',
                    label: 'words',
                    icon: Icons.auto_stories_rounded,
                    tint: AppColors.purple,
                  ),
                ),
                const SizedBox(width: AppSpace.sm + 2),
                Expanded(
                  child: StatTile(value: '${l.xp}', label: 'XP', icon: Icons.auto_awesome_rounded),
                ),
                const SizedBox(width: AppSpace.sm + 2),
                Expanded(
                  child: StatTile(
                    value: '${ref.watch(milestonesProvider).where((m) => m.done).length}',
                    label: 'abilities',
                    icon: Icons.flag_rounded,
                    tint: AppColors.teal,
                    onTap: () => context.go('/grow'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xl - 4),
            const SectionLabel('Learning'),
            _Row(
              icon: Icons.track_changes_rounded,
              label: 'Daily goal',
              value: s.goal.label,
              onTap: () => _pickGoal(context, s.goal, (g) => update((x) => x.copyWith(goal: g))),
            ),
            _Row(
              icon: Icons.translate_rounded,
              label: 'Show meanings in',
              value: _baseLangNames[s.baseLang] ?? 'English',
              onTap: () => _pickBase(context, s.baseLang, (b) => update((x) => x.copyWith(baseLang: b))),
            ),
            _Row(
              icon: Icons.language_rounded,
              label: 'My languages',
              value: pack?.meta.name ?? '',
              onTap: () => context.push('/packs'),
            ),
            _Row(
              icon: Icons.emoji_events_rounded,
              label: 'Achievements',
              value: '',
              onTap: () => context.push('/grow/achievements'),
            ),
            const SizedBox(height: AppSpace.md),
            const SectionLabel('App'),
            _Row(
              icon: s.voiceEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
              label: 'Voice & Audio',
              value: s.voiceEnabled ? engineLabel(s.engine) : 'Off',
              onTap: () => context.push('/voice'),
            ),
            _SwitchRow(
              key: const Key('reduce-motion'),
              icon: Icons.motion_photos_off_rounded,
              label: 'Reduce motion',
              subtitle: 'Calmer screens: no flips, bounces or confetti',
              value: s.reduceMotion,
              onChanged: (v) => update((x) => x.copyWith(reduceMotion: v)),
            ),
            _SwitchRow(
              key: const Key('haptics'),
              icon: Icons.vibration_rounded,
              label: 'Haptics',
              subtitle: 'A gentle tap when you get one right',
              value: s.haptics,
              onChanged: (v) => update((x) => x.copyWith(haptics: v)),
            ),
            _Row(
              icon: Icons.notifications_none_rounded,
              label: 'Notifications',
              value: '',
              onTap: () => context.push('/home/notifications'),
            ),
            _Row(
              icon: Icons.workspace_premium_rounded,
              label: 'Mozhi Plus',
              value: 'Free in beta',
              onTap: () => context.push('/premium'),
            ),
            _Row(
              icon: Icons.info_outline_rounded,
              label: 'About & licences',
              value: '',
              onTap: () => showLicensePage(context: context, applicationName: 'Mozhi'),
            ),
            if (kDebugMode)
              _Row(
                icon: Icons.palette_outlined,
                label: 'Design gallery',
                value: 'debug',
                onTap: () => context.push('/gallery'),
              ),
          ],
        ),
      ),
    );
  }

  static Future<void> _editName(BuildContext context, String current, ValueChanged<String> save) async {
    final controller = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('What should Kili call you?'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Save')),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.trim().isNotEmpty) save(name.trim());
  }

  static Future<void> _pickGoal(BuildContext context, DailyGoal current, ValueChanged<DailyGoal> save) =>
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.cream,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl - 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily goal', style: AppTypography.display(size: 22)),
                const SizedBox(height: AppSpace.md),
                for (final g in DailyGoal.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
                    child: GoalOption(
                      goal: g,
                      selected: g == current,
                      onTap: () {
                        save(g);
                        Navigator.pop(context);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      );

  static Future<void> _pickBase(BuildContext context, String current, ValueChanged<String> save) =>
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.cream,
        builder: (context) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl - 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Show meanings in', style: AppTypography.display(size: 22)),
                const SizedBox(height: AppSpace.md),
                Wrap(
                  spacing: AppSpace.sm,
                  children: [
                    for (final MapEntry(key: code, value: name) in _baseLangNames.entries)
                      MozhiChip(
                        label: name,
                        selected: code == current,
                        onTap: () {
                          save(code);
                          Navigator.pop(context);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value, required this.onTap});
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.sm),
    child: MozhiCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.orange),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(label, style: AppTypography.ui(weight: FontWeight.w600)),
          ),
          if (value.isNotEmpty)
            Flexible(
              child: ScriptText(value, size: 12.5, color: AppColors.ink3, weight: FontWeight.w500, maxLines: 1),
            ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.ink3),
        ],
      ),
    ),
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.sm),
    child: MozhiCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          secondary: Icon(icon, size: 20, color: AppColors.orange),
          title: Text(label, style: AppTypography.ui(weight: FontWeight.w600)),
          subtitle: Text(subtitle, style: AppTypography.ui(size: 11.5, color: AppColors.ink2)),
          value: value,
          activeThumbColor: AppColors.teal,
          onChanged: onChanged,
        ),
      ),
    ),
  );
}
