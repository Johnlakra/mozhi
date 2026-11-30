import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'packs_providers.dart';
import 'packs_screen.dart';

/// 21 · Pack detail & download — word count, size, licence + attribution,
/// audio status, per-language progress; download with progress + pause,
/// switch, update, and remove (bundled Malayalam always stays).
class PackDetailScreen extends ConsumerWidget {
  const PackDetailScreen({super.key, required this.packId});
  final String packId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(packDetailProvider(packId));
    return Scaffold(
      appBar: AppBar(),
      body: switch (detail) {
        AsyncData(value: final d?) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, 0, AppSpace.xl - 4, AppSpace.xl),
          children: [
            Row(
              children: [
                PackGlyph(listing: d.listing, size: 64),
                const SizedBox(width: AppSpace.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.title, style: AppTypography.display(size: 26)),
                      Text(
                        d.active
                            ? 'You are learning this'
                            : d.installed
                            ? 'On this device · works offline'
                            : d.comingSoon
                            ? 'Coming soon'
                            : 'Available to download',
                        style: AppTypography.ui(size: 12.5, color: AppColors.ink3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xl - 4),
            TileGrid(
              children: [
                StatTile(value: '${d.words}', label: 'words & phrases', icon: Icons.style_rounded),
                StatTile(
                  value: d.listing.sizeLabel,
                  label: 'download size',
                  icon: Icons.sd_storage_rounded,
                  tint: AppColors.purple,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            MozhiCard(
              child: Column(
                children: [
                  _Fact(
                    icon: Icons.volume_up_rounded,
                    label: 'Audio',
                    value: d.listing.hasAudio || (d.meta?.audioIncluded ?? false)
                        ? 'Clips included (cached offline)'
                        : 'On-device voice when available',
                  ),
                  _Fact(icon: Icons.translate_rounded, label: 'Meanings in', value: _bases(d.meta?.baseLangs)),
                  _Fact(icon: Icons.gavel_rounded, label: 'Licence', value: d.license),
                  if (d.attribution.isNotEmpty)
                    _Fact(icon: Icons.favorite_border_rounded, label: 'Credit', value: d.attribution),
                  if (d.meta?.version ?? d.listing.version case final v?)
                    _Fact(icon: Icons.tag_rounded, label: 'Version', value: v),
                ],
              ),
            ),
            if (d.installed) ...[const SizedBox(height: AppSpace.lg), _ProgressCard(packId: d.listing.id)],
            const SizedBox(height: AppSpace.xl - 4),
            _Actions(d: d),
          ],
        ),
        AsyncData() || AsyncError() => Center(
          child: Text("Kili couldn't find that pack.", style: AppTypography.ui(color: AppColors.ink2)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  static String _bases(List<String>? codes) {
    const names = {'en': 'English', 'hi': 'Hindi', 'pa': 'Punjabi', 'ml': 'Malayalam', 'ta': 'Tamil'};
    final list = codes ?? const ['en'];
    return list.map((c) => names[c] ?? c).join(' · ');
  }
}

/// "Your progress in this language" — each pack keeps its own FSRS state.
class _ProgressCard extends ConsumerWidget {
  const _ProgressCard({required this.packId});
  final String packId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(packProgressProvider(packId));
    return TileGrid(
      children: [
        StatTile(value: '${p.known}', label: 'known', icon: Icons.auto_stories_rounded, tint: AppColors.teal),
        StatTile(value: '${p.due}', label: 'to review', icon: Icons.replay_rounded, tint: AppColors.orange),
        StatTile(value: '${p.xp}', label: 'XP here', icon: Icons.auto_awesome_rounded, tint: AppColors.purple),
      ],
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.d});
  final PackDetail d;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dl = ref.watch(downloadsProvider.select((m) => m[d.listing.id]));
    final downloads = ref.read(downloadsProvider.notifier);

    Widget hint(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppTypography.ui(size: 12, color: AppColors.ink3),
      ),
    );

    final children = <Widget>[];
    if (dl != null && (dl.busy || dl.phase == DownloadPhase.paused)) {
      final pct = dl.fraction == null ? '' : ' ${(dl.fraction! * 100).round()}%';
      children.addAll([
        MozhiBar(value: dl.fraction ?? 0),
        hint(dl.busy ? 'Downloading…$pct' : 'Paused$pct'),
        const SizedBox(height: AppSpace.md),
        if (dl.busy)
          MozhiButton.ghost(label: 'Pause', icon: Icons.pause_rounded, onPressed: () => downloads.pause(d.listing.id))
        else
          MozhiButton(label: 'Resume', icon: Icons.play_arrow_rounded, onPressed: () => downloads.start(d.listing)),
      ]);
    } else if (d.active) {
      children.add(
        MozhiButton(label: 'Keep learning', icon: Icons.play_arrow_rounded, onPressed: () => context.go('/learn')),
      );
    } else if (d.canSwitch) {
      children.add(
        MozhiButton(
          label: 'Learn ${d.listing.name}',
          icon: Icons.swap_horiz_rounded,
          onPressed: () async {
            await ref.read(packControllerProvider).switchTo(d.listing.id);
            if (context.mounted) context.go('/home');
          },
        ),
      );
    } else if (d.downloadable) {
      children.addAll([
        MozhiButton(
          label: dl?.phase == DownloadPhase.failed ? 'Try again' : 'Download · ${d.listing.sizeLabel}',
          icon: Icons.download_rounded,
          onPressed: () => downloads.start(d.listing),
        ),
        hint(dl?.message ?? 'Checked for integrity, then saved on your device — it works offline after this.'),
      ]);
    } else {
      children.addAll([
        const MozhiButton(label: 'Coming soon', icon: Icons.hourglass_empty_rounded, onPressed: null),
        hint('This pack is on its way. Everything you learn stays on your device either way.'),
      ]);
    }

    if (d.updateAvailable && !(dl?.busy ?? false)) {
      children.addAll([
        const SizedBox(height: AppSpace.sm),
        MozhiButton.ghost(
          label: 'Update to ${d.listing.version}',
          icon: Icons.system_update_alt_rounded,
          onPressed: () => downloads.start(d.listing),
        ),
        hint('Updating keeps your progress.'),
      ]);
    }
    if (d.removable && !(dl?.busy ?? false)) {
      children.addAll([
        const SizedBox(height: AppSpace.sm),
        MozhiButton.ghost(
          label: 'Remove from device',
          icon: Icons.delete_outline_rounded,
          onPressed: () => _confirmRemove(context, ref),
        ),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children);
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${d.title}?'),
        content: const Text(
          'Its cards leave this device. Kili keeps your progress, so it comes back if you add the pack again.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(packControllerProvider).remove(d.listing.id);
    if (!context.mounted) return;
    context.canPop() ? context.pop() : context.go('/packs');
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 18, color: AppColors.orange),
        const SizedBox(width: AppSpace.md),
        Text(label, style: AppTypography.ui(size: 13, weight: FontWeight.w600)),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.ui(size: 12.5, color: AppColors.ink2),
          ),
        ),
      ],
    ),
  );
}
