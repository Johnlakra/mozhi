import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// 06 · Sign in / guest. Accounts are optional (and not built yet): progress
/// lives on this device, so "Continue as guest" is the whole flow today.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.cream),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            children: [
              const Spacer(),
              const KiliMascot(size: 120),
              const SizedBox(height: AppSpace.lg),
              Text('Your words stay with you', textAlign: TextAlign.center, style: AppTypography.display(size: 26)),
              const SizedBox(height: AppSpace.sm),
              Text(
                'Mozhi keeps your progress safely on this device — no account needed. '
                'Sync across devices is coming later.',
                textAlign: TextAlign.center,
                style: AppTypography.ui(color: AppColors.ink2),
              ),
              const Spacer(),
              const MozhiButton(label: 'Sign in (coming soon)', onPressed: null, icon: Icons.lock_open_rounded),
              const SizedBox(height: AppSpace.sm),
              MozhiButton.ghost(label: 'Continue as guest', onPressed: () => context.push('/onboarding/language')),
            ],
          ),
        ),
      ),
    );
  }
}
