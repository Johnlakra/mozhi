import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';

/// Shared layout for the onboarding steps: calm gradient, back arrow, a
/// 4-dot step indicator, scrollable body and one big call to action.
class OnboardingFrame extends StatelessWidget {
  const OnboardingFrame({
    super.key,
    required this.step,
    required this.child,
    required this.actionLabel,
    required this.onAction,
    this.secondary,
  });

  /// 0 = welcome … 3 = daily goal.
  final int step;
  final Widget child;
  final String actionLabel;
  final VoidCallback? onAction;

  /// Optional quiet link under the main button (e.g. "Skip").
  final Widget? secondary;

  static const steps = 4;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.calmGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.sm, AppSpace.sm, AppSpace.xl, 0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 48,
                      child: context.canPop()
                          ? IconButton(
                              tooltip: 'Back',
                              icon: const Icon(Icons.arrow_back_rounded),
                              onPressed: () => context.pop(),
                            )
                          : null,
                    ),
                    for (var i = 0; i < steps; i++)
                      Expanded(
                        child: AnimatedContainer(
                          duration: AppMotion.of(context, AppMotion.medium),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 5,
                          decoration: BoxDecoration(
                            color: i <= step ? AppColors.orange : AppColors.line,
                            borderRadius: BorderRadius.circular(AppRadii.pill),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(child: child),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.sm, AppSpace.xl - 4, AppSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MozhiButton(label: actionLabel, onPressed: onAction),
                    ?secondary,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
