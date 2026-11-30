import 'package:material_ui/material_ui.dart';

import '../../../common/widgets/mozhi_widgets.dart';
import '../../../core/services/speech/pronunciation_scorer.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../speech_providers.dart';

/// Live input level while recording — simple bars, no animation needed.
class SpeechWaveform extends StatelessWidget {
  const SpeechWaveform({super.key, required this.levels, this.height = 36, this.color = AppColors.teal});

  final List<double> levels;
  final double height;
  final Color color;

  static const bars = 28;

  @override
  Widget build(BuildContext context) {
    final padded = [...List<double>.filled((bars - levels.length).clamp(0, bars), 0), ...levels];
    return Semantics(
      label: 'Listening',
      child: SizedBox(
        height: height,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final l in padded.take(bars))
              Container(
                width: 4,
                height: 4 + (height - 4) * l.clamp(0.0, 1.0),
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
              ),
          ],
        ),
      ),
    );
  }
}

/// What the mic area shows for the current attempt: getting ready, a live
/// waveform, "listening back", a score, or a gentle self-rate note.
class AttemptStatus extends StatelessWidget {
  const AttemptStatus({super.key, required this.attempt, this.showScore = true});

  final SpeechAttemptState attempt;

  /// Role-play shows its score on the chat bubble instead.
  final bool showScore;

  @override
  Widget build(BuildContext context) {
    return switch (attempt.phase) {
      AttemptPhase.idle => const SizedBox.shrink(),
      AttemptPhase.starting => _line('Getting the mic ready…'),
      AttemptPhase.listening => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpeechWaveform(levels: attempt.levels),
          const SizedBox(height: AppSpace.xs),
          _line('Listening… tap ■ when you\'re done'),
        ],
      ),
      AttemptPhase.thinking => _line('Kili is listening back…'),
      AttemptPhase.scored =>
        showScore && attempt.result != null ? ScoreCard(result: attempt.result!) : const SizedBox.shrink(),
      AttemptPhase.fallback => FallbackNote(message: attempt.fallbackMessage ?? ''),
    };
  }

  Widget _line(String text) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.sm),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.ui(size: 12.5, color: AppColors.ink2),
    ),
  );
}

/// A soft, inline note (never a dialog) pointing at the self-rate path.
class FallbackNote extends StatelessWidget {
  const FallbackNote({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.md),
    child: MozhiCard(
      key: const Key('speech-fallback'),
      color: AppColors.warnTint,
      borderColor: AppColors.butter,
      padding: const EdgeInsets.all(AppSpace.md),
      child: Row(
        children: [
          const KiliMascot(size: 36, animated: false),
          const SizedBox(width: AppSpace.sm + 2),
          Expanded(
            child: Text(message, style: AppTypography.ui(size: 12.5, color: AppColors.ink)),
          ),
        ],
      ),
    ),
  );
}

/// The encouraging result: %, a warm headline, and the syllables worth
/// another listen tinted softly (no red crosses).
class ScoreCard extends StatelessWidget {
  const ScoreCard({super.key, required this.result});
  final ScoreResult result;

  @override
  Widget build(BuildContext context) {
    final good = result.understood;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md),
      child: MozhiCard(
        key: const Key('speech-score'),
        color: good ? AppColors.okTint : AppColors.orangeTint,
        borderColor: good ? AppColors.okLine : AppColors.peach,
        padding: const EdgeInsets.all(AppSpace.md + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '${result.percent}%',
                  style: AppTypography.display(size: 30, color: good ? AppColors.tealDeep : AppColors.orangeDeep),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(result.headline, style: AppTypography.ui(size: 15, weight: FontWeight.w700)),
                      Text(result.encouragement, style: AppTypography.ui(size: 12, color: AppColors.ink2)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.sm + 2),
            Wrap(spacing: 3, runSpacing: 4, children: [for (final s in result.syllables) _SyllableChip(s)]),
            if (result.toPolish.isNotEmpty) ...[
              const SizedBox(height: AppSpace.sm),
              Text(
                'Listen again for: ${result.toPolish.join(' · ')}',
                style: AppTypography.ui(size: 11.5, color: AppColors.ink2),
              ),
            ],
            const SizedBox(height: AppSpace.xs),
            Text('Kili heard: "${result.transcript}"', style: AppTypography.ui(size: 11, color: AppColors.ink3)),
          ],
        ),
      ),
    );
  }
}

class _SyllableChip extends StatelessWidget {
  const _SyllableChip(this.s);
  final SyllableScore s;

  @override
  Widget build(BuildContext context) {
    if (s.isSpace) return const SizedBox(width: 8);
    final (bg, fg) = switch (s.match) {
      SyllableMatch.good => (AppColors.mint, AppColors.tealDeep),
      SyllableMatch.close => (AppColors.butter, AppColors.plum),
      SyllableMatch.off => (AppColors.peach, AppColors.plum),
    };
    return Semantics(
      label: '${s.text}: ${s.match == SyllableMatch.good ? 'clear' : 'listen again'}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadii.sm)),
        child: ScriptText(s.text, size: 17, color: fg),
      ),
    );
  }
}
