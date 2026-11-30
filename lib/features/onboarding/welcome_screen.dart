import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'onboarding_frame.dart';
import 'onboarding_providers.dart';

/// 02 · Welcome — meet Kili, optionally share a name. No account needed.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  late final _name = TextEditingController(text: ref.read(onboardingProvider).name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingFrame(
      step: 0,
      actionLabel: 'Get started',
      onAction: () => context.push('/onboarding/language'),
      secondary: TextButton(
        onPressed: () => context.push('/onboarding/account'),
        child: const Text('Already learning? Sign in'),
      ),
      child: ListView(
        padding: const EdgeInsets.all(AppSpace.xl),
        children: [
          const SizedBox(height: AppSpace.lg),
          const Center(child: KiliMascot(size: 160, mood: KiliMood.happy)).popIn(context),
          const SizedBox(height: AppSpace.lg),
          Text("Hi, I'm Kili!\nLet's talk.", textAlign: TextAlign.center, style: AppTypography.display(size: 34)),
          const SizedBox(height: AppSpace.md),
          Text(
            'Learn to be understood — the most useful words first, speaking from day one, grammar only when you want it.',
            textAlign: TextAlign.center,
            style: AppTypography.ui(color: AppColors.ink2),
          ),
          const SizedBox(height: AppSpace.xl - 2),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            onChanged: ref.read(onboardingProvider.notifier).setName,
            decoration: InputDecoration(
              hintText: 'What should Kili call you? (optional)',
              filled: true,
              fillColor: AppColors.paper,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md), borderSide: BorderSide.none),
            ),
          ),
        ],
      ),
    );
  }
}
