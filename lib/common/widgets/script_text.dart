import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Renders text in the right font for its script:
/// Malayalam → Baloo Chettan 2, Hindi → Noto Sans Devanagari,
/// Punjabi → Noto Sans Gurmukhi, everything else → Poppins — each with the
/// bundled fallback chain so mixed-script strings still shape correctly.
///
/// The script is detected from the text unless [script] is given.
///
/// Large-text safe: it honours the user's text scale, wraps instead of
/// clipping (unless [maxLines] is set), and uses even leading so stacked
/// Malayalam vowel signs never get cut off at the top or bottom.
class ScriptText extends StatelessWidget {
  const ScriptText(
    this.text, {
    super.key,
    this.script,
    this.size = 16,
    this.weight = FontWeight.w600,
    this.color = AppColors.ink,
    this.align,
    this.maxLines,
    this.semanticsLabel,
  });

  final String text;
  final Script? script;
  final double size;
  final FontWeight weight;
  final Color color;
  final TextAlign? align;
  final int? maxLines;
  final String? semanticsLabel;

  /// The script this widget renders [text] as.
  Script get resolvedScript => script ?? AppTypography.detect(text);

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    maxLines: maxLines,
    softWrap: true,
    overflow: maxLines == null ? TextOverflow.visible : TextOverflow.ellipsis,
    semanticsLabel: semanticsLabel,
    style: AppTypography.forScript(resolvedScript, size: size, weight: weight, color: color),
  );
}
