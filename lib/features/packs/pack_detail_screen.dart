import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'packs_providers.dart';
import 'packs_screen.dart';

/// 21 · Pack detail & download — word count, size, licence, audio status.
/// Switching to an on-device pack is instant; remote downloads are Phase 6.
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
                      Text(d.meta?.name ?? d.listing.name, style: AppTypography.display(size: 26)),
                      Text(
                        d.active
                            ? 'You are learning this'
                            : d.installed
                            ? 'On this device · works offline'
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
                  value: '${d.listing.sizeMB < 1 ? '<1' : d.listing.sizeMB.toStringAsFixed(0)} MB',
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
                  if (d.meta != null) _Fact(icon: Icons.tag_rounded, label: 'Version', value: d.meta!.version),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl - 4),
            if (d.active)
              MozhiButton(label: 'Keep learning', icon: Icons.play_arrow_rounded, onPressed: () => context.go('/learn'))
            else if (d.canSwitch)
              MozhiButton(
                label: 'Switch to ${d.listing.name}',
                icon: Icons.swap_horiz_rounded,
                onPressed: () async {
                  await ref.read(packControllerProvider).switchTo(d.listing.id);
                  if (context.mounted) context.go('/home');
                },
              )
            else ...[
              const MozhiButton(label: 'Download (coming soon)', icon: Icons.download_rounded, onPressed: null),
              const SizedBox(height: AppSpace.sm),
              Text(
                'This pack is on its way. Everything you learn stays on your device either way.',
                textAlign: TextAlign.center,
                style: AppTypography.ui(size: 12, color: AppColors.ink3),
              ),
            ],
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
