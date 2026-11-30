import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// 24 · Premium (optional). Nothing core is ever behind it — learning,
/// reviews, script, quizzes, milestones and speaking stay free. During the
/// beta it is informational only; no purchases are wired.
class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  static const _perks = [
    (Icons.record_voice_over_rounded, 'Unlimited natural voices', 'Online Sarvam audio for every card'),
    (Icons.language_rounded, 'Every language pack', 'Hindi, Tamil and more as they land'),
    (Icons.insights_rounded, 'Deeper stats', 'Retention trends and personal FSRS tuning'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, 0, AppSpace.xl - 4, AppSpace.xl),
        children: [
          GradientCard(
            gradient: AppColors.dreamGradient,
            decoration: const KiliMascot(size: 84, mood: KiliMood.celebrate, animated: false),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mozhi Plus', style: AppTypography.display(size: 30, color: AppColors.onAccent)),
                Text(
                  'Extras for keen learners.\nThe core app is free, always.',
                  style: AppTypography.ui(color: AppColors.onAccent),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          for (final (icon, title, body) in _perks)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
              child: MozhiCard(
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.purpleDeep),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: AppTypography.ui(weight: FontWeight.w700)),
                          Text(body, style: AppTypography.ui(size: 12, color: AppColors.ink3)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpace.md),
          Text(
            'Everything is free while Mozhi is in beta. Enjoy!',
            textAlign: TextAlign.center,
            style: AppTypography.ui(weight: FontWeight.w600, color: AppColors.tealDeep),
          ),
          const SizedBox(height: AppSpace.md),
          MozhiButton(label: 'Keep learning', onPressed: () => context.go('/home')),
        ],
      ),
    );
  }
}
