import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/mozhi_widgets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';

enum OptionState { idle, right, almost }

/// An answer row. Wrong picks are marked gently ("almost"), never a red cross.
class AnswerOption extends StatelessWidget {
  const AnswerOption({super.key, required this.label, required this.state, this.onTap, this.script = false});
  final String label;
  final OptionState state;
  final VoidCallback? onTap;

  /// Render [label] as target-language script.
  final bool script;

  @override
  Widget build(BuildContext context) => MozhiCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: 14),
    borderColor: switch (state) {
      OptionState.right => AppColors.ok,
      OptionState.almost => AppColors.warn,
      OptionState.idle => null,
    },
    color: switch (state) {
      OptionState.right => AppColors.okTint,
      OptionState.almost => AppColors.warnTint,
      OptionState.idle => null,
    },
    child: Row(
      children: [
        Expanded(
          child: script ? ScriptText(label, size: 18) : Text(label, style: AppTypography.ui(weight: FontWeight.w600)),
        ),
        if (state == OptionState.right) const Icon(Icons.check_circle_rounded, color: AppColors.ok),
      ],
    ),
  );
}
