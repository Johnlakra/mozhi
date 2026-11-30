import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'speak_providers.dart';

/// 16 · Conversation role-play. Kili plays the other person; the learner
/// picks (or says) a reply. Works silently — 🔊 shows only with audio.
class RoleplayScreen extends ConsumerWidget {
  const RoleplayScreen({super.key, required this.scenarioId});
  final String scenarioId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(roleplayProvider(scenarioId));
    final notifier = ref.read(roleplayProvider(scenarioId).notifier);
    final locale = ref.watch(activePackProvider).valueOrNull?.meta.ttsLocale ?? 'ml-IN';

    if (state == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text('That conversation is not here yet.', style: AppTypography.ui(color: AppColors.ink2)),
        ),
      );
    }
    final turn = state.current;

    return Scaffold(
      appBar: AppBar(title: Text('${state.scenario.emoji} ${state.scenario.title}')),
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.speakGradient),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl - 4, vertical: AppSpace.sm),
                children: [
                  for (final line in state.log)
                    _Bubble(line: line, locale: locale).fadeSlideIn(context, duration: 250.ms, slide: 0.15),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.xl - 4),
                child: turn == null
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const KiliMascot(size: 72, mood: KiliMood.celebrate),
                          const SizedBox(height: AppSpace.sm),
                          Text(
                            'Kollam! ${state.scenario.win}',
                            textAlign: TextAlign.center,
                            style: AppTypography.ui(weight: FontWeight.w700, color: AppColors.tealDeep),
                          ),
                          const SizedBox(height: AppSpace.md),
                          Row(
                            children: [
                              Expanded(
                                child: MozhiButton.ghost(label: 'Play again', onPressed: notifier.restart),
                              ),
                              const SizedBox(width: AppSpace.md),
                              Expanded(
                                child: MozhiButton(label: 'Done', onPressed: () => context.pop()),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Your reply — say it out loud, then tap',
                            style: AppTypography.ui(size: 12, color: AppColors.ink3),
                          ),
                          const SizedBox(height: AppSpace.sm),
                          for (final o in turn.replies)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpace.sm),
                              child: MozhiCard(
                                onTap: () => notifier.reply(o),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: AppSpace.md),
                                child: Row(
                                  children: [
                                    Expanded(child: ScriptText(o.ml, size: 15)),
                                    const SizedBox(width: AppSpace.sm),
                                    Flexible(
                                      child: Text(
                                        o.en,
                                        textAlign: TextAlign.end,
                                        style: AppTypography.ui(size: 11.5, color: AppColors.ink3),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.line, required this.locale});
  final ChatLine line;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final mine = line.mine;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpace.sm + 2),
        padding: const EdgeInsets.all(AppSpace.md),
        constraints: const BoxConstraints(maxWidth: 290),
        decoration: BoxDecoration(
          gradient: mine ? AppColors.warmGradient : null,
          color: mine ? null : AppColors.lavender,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: ScriptText(line.ml, size: 15, color: mine ? AppColors.onAccent : AppColors.plum)),
                if (!mine) ...[
                  const SizedBox(width: 6),
                  ListenButton(text: line.ml, locale: locale, size: 28, filled: false),
                ],
              ],
            ),
            Text(line.en, style: AppTypography.ui(size: 11, color: mine ? AppColors.onAccentMuted : AppColors.ink3)),
            if (mine && !line.model)
              Text(
                'Understood! Locals also say it another way — keep going.',
                style: AppTypography.ui(size: 10.5, color: AppColors.onAccent),
              ),
          ],
        ),
      ),
    );
  }
}
