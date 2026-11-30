import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/srs/fsrs.dart';
import 'learn_providers.dart';
import 'widgets/tracing_pad.dart';

/// 14 · Script learn — every letter, open to tap in any order. Pure
/// visual/motor practice; no audio needed (🔊 appears only if available).
class ScriptScreen extends ConsumerWidget {
  const ScriptScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = ref.watch(scriptSectionsProvider);
    final states = ref.watch(learningProvider.select((l) => l.states));

    return Scaffold(
      appBar: AppBar(title: const Text('Read & trace')),
      body: sections == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.xs, AppSpace.xl - 4, AppSpace.xl),
              children: [
                MozhiCard(
                  color: AppColors.lavenderWash,
                  borderColor: AppColors.purpleLine,
                  child: Row(
                    children: [
                      const KiliMascot(size: 48, animated: false),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Text(
                          'Tap any letter to trace it. Malayalam reads left to right, just like English.',
                          style: AppTypography.ui(size: 12.5, color: AppColors.purpleDeep),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.lg),
                for (final s in sections) ...[
                  SectionHeader(
                    s.label,
                    subtitle:
                        '${s.letters.where((c) => states[c.key]?.phase == CardPhase.review).length} of ${s.letters.length} known',
                  ),
                  GridView.count(
                    // Fewer, bigger tiles at large text sizes so letters never clip.
                    crossAxisCount: MediaQuery.textScalerOf(context).scale(10) > 15 ? 3 : 5,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpace.sm,
                    crossAxisSpacing: AppSpace.sm,
                    children: [
                      for (final c in s.letters)
                        Semantics(
                          label: 'Letter ${c.roman}',
                          button: true,
                          excludeSemantics: true,
                          child: MozhiCard(
                            padding: EdgeInsets.zero,
                            radius: AppRadii.md,
                            color: (states[c.key]?.isNew ?? true) ? null : AppColors.okTint,
                            borderColor: (states[c.key]?.isNew ?? true) ? null : AppColors.okLine,
                            onTap: () => context.push('/learn/script/${c.id}'),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ScriptText(c.front, size: 24, color: AppColors.plum),
                                    Text(c.roman, style: AppTypography.ui(size: 10, color: AppColors.ink3)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                ],
                MozhiButton.ghost(
                  label: 'Review letters as flashcards',
                  icon: Icons.style_rounded,
                  onPressed: () => context.push('/review?tag=milestone%3Aread'),
                ),
              ],
            ),
    );
  }
}

/// 14b · Trace one letter, then move on to the next.
class TraceScreen extends ConsumerStatefulWidget {
  const TraceScreen({super.key, required this.cardId});
  final int cardId;

  @override
  ConsumerState<TraceScreen> createState() => _TraceScreenState();
}

class _TraceScreenState extends ConsumerState<TraceScreen> {
  bool _traced = false;
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final card = ref.watch(scriptLetterProvider(widget.cardId));
    final next = ref.watch(nextScriptLetterProvider(widget.cardId));
    final locale = ref.watch(activePackProvider).valueOrNull?.meta.ttsLocale ?? 'ml-IN';

    if (card == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: ref.watch(activePackProvider).isLoading
              ? const CircularProgressIndicator()
              : Text('That letter is not in this pack.', style: AppTypography.ui(color: AppColors.ink2)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Trace ${card.roman}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, 0, AppSpace.xl - 4, AppSpace.lg),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScriptText(card.front, size: 40, color: AppColors.plum),
                  const SizedBox(width: AppSpace.md),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(card.roman, style: AppTypography.ui(size: 18, weight: FontWeight.w700)),
                        Text(card.meaning('en'), style: AppTypography.ui(size: 12, color: AppColors.ink3)),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  ListenButton(text: card.front, locale: locale, clipPath: card.audioPath, size: 40),
                ],
              ),
              if (card.note.isNotEmpty)
                Text(
                  card.note,
                  textAlign: TextAlign.center,
                  style: AppTypography.ui(size: 12, color: AppColors.ink2),
                ),
              const SizedBox(height: AppSpace.md),
              Expanded(
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, c) => TracingPad(
                      key: ValueKey('${card.key}-$_attempt'),
                      glyph: card.front,
                      size: (c.maxWidth < c.maxHeight ? c.maxWidth : c.maxHeight).clamp(160.0, 340.0),
                      onTraced: () {
                        setState(() => _traced = true);
                        ref.read(scriptPracticeProvider.notifier).completeTrace(card);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                _traced ? 'Kollam! Your hand is learning the shape.' : 'Follow the shape — any way that feels natural.',
                textAlign: TextAlign.center,
                style: AppTypography.ui(weight: FontWeight.w600, color: _traced ? AppColors.tealDeep : AppColors.ink2),
              ),
              const SizedBox(height: AppSpace.md),
              Row(
                children: [
                  Expanded(
                    child: MozhiButton.ghost(
                      label: 'Again',
                      icon: Icons.refresh_rounded,
                      onPressed: () => setState(() {
                        _attempt++;
                        _traced = false;
                      }),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: MozhiButton(
                      label: 'Next letter',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: next == null ? null : () => context.pushReplacement('/learn/script/${next.id}'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
