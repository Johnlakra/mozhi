import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'packs_providers.dart';

/// 20b · Import a custom deck. Today: paste a Mozhi pack (JSON). File
/// picking and Anki (.apkg/.csv) mapping arrive in Phase 6.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _text = TextEditingController();
  String? _message;
  bool _ok = false;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    setState(() => _busy = true);
    try {
      final pack = await ref.read(packControllerProvider).importJson(_text.text);
      setState(() {
        _ok = true;
        _message = 'Added "${pack.meta.name}" with ${pack.cards.length} cards. It uses your on-device voice.';
      });
    } on FormatException catch (e) {
      setState(() {
        _ok = false;
        _message = "That doesn't look like a Mozhi pack yet — ${e.message}";
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Import a deck')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
        children: [
          Text(
            'Paste a Mozhi pack ({"pack": {…}, "cards": […]}). Anki and file import are coming soon.',
            style: AppTypography.ui(size: 12.5, color: AppColors.ink2),
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            controller: _text,
            minLines: 8,
            maxLines: 14,
            style: AppTypography.ui(size: 12),
            decoration: InputDecoration(
              hintText: '{"pack": {"id": "my-deck", …}, "cards": [ … ]}',
              filled: true,
              fillColor: AppColors.paper,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          if (_message != null) ...[
            MozhiCard(
              color: _ok ? AppColors.okTint : AppColors.warnTint,
              borderColor: _ok ? AppColors.okLine : AppColors.peach,
              child: Text(
                _message!,
                style: AppTypography.ui(size: 12.5, color: _ok ? AppColors.tealDeep : AppColors.ink),
              ),
            ),
            const SizedBox(height: AppSpace.md),
          ],
          MozhiButton(
            label: _busy ? 'Importing…' : 'Import',
            icon: Icons.file_download_done_rounded,
            onPressed: _busy ? null : _import,
          ),
          if (_ok) ...[
            const SizedBox(height: AppSpace.sm),
            MozhiButton.ghost(label: 'Back to Languages', onPressed: () => context.pop()),
          ],
        ],
      ),
    );
  }
}
