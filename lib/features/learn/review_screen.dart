import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/services/audio/audio_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/flashcard.dart';
import '../../data/models/language_pack.dart';
import '../../data/srs/review_queue.dart';
import 'learn_providers.dart';
import 'widgets/answer_option.dart';
import 'widgets/tracing_pad.dart';

typedef AnswerCallback = void Function({required bool gotIt});

/// 10 / 11 · Flashcards — the core loop. Works fully offline with voice off:
/// the queue never contains audio-required items when audio is unavailable
/// (they arrive as silent variants), and a listening item whose audio fails
/// degrades to a reading item in place.
///
/// Flow: flashcards → quick quiz → lesson complete.
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key, this.filter});

  /// null = daily mix, `cat:<Category>` or `tag:<tag>`.
  final String? filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = reviewSessionProvider(filter);
    ref.listen(provider.select((s) => s.valueOrNull?.done ?? false), (was, done) {
      if (done && was != true) {
        final cards = ref.read(lessonResultProvider)?.cards.length ?? 0;
        context.pushReplacement(cards >= 3 ? '/quiz' : '/complete');
      }
    });
    final session = ref.watch(provider);
    final pack = ref.watch(activePackProvider).valueOrNull;

    return switch (session) {
      AsyncData(:final value) when value.empty => _AllCaughtUp(filtered: filter != null),
      AsyncData(:final value) when pack != null && value.current != null => _ReviewBody(
        state: value,
        pack: pack,
        onAnswer: ({required gotIt}) => ref.read(provider.notifier).answer(gotIt: gotIt),
      ),
      AsyncError() => const _AllCaughtUp(trouble: true),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

class _ReviewBody extends StatelessWidget {
  const _ReviewBody({required this.state, required this.pack, required this.onAnswer});
  final ReviewState state;
  final LanguagePack pack;
  final AnswerCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    final item = state.current!;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.calmGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.sm, AppSpace.xs, AppSpace.xl - 4, AppSpace.sm),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => context.canPop() ? context.pop() : context.go('/learn'),
                    ),
                    Expanded(child: MozhiBar(value: state.progress)),
                    const SizedBox(width: AppSpace.md),
                    Text(
                      '${state.index + 1}/${state.items.length}',
                      style: AppTypography.ui(size: 12, weight: FontWeight.w700, color: AppColors.ink2),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.medium),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(a),
                      child: child,
                    ),
                  ),
                  child: KeyedSubtree(
                    key: ValueKey('${item.card.key}-${state.index}'),
                    child: switch (item.exercise) {
                      ExerciseType.multipleChoice => _ChoiceExercise(item: item, pack: pack, onAnswer: onAnswer),
                      ExerciseType.listening => _ChoiceExercise(
                        item: item,
                        pack: pack,
                        onAnswer: onAnswer,
                        listening: true,
                      ),
                      ExerciseType.tracing => _TraceExercise(item: item, onAnswer: onAnswer),
                      ExerciseType.flashcard => _FlashcardExercise(item: item, pack: pack, onAnswer: onAnswer),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small tag above an exercise: "New word", "Reading version".
class _ItemBadges extends StatelessWidget {
  const _ItemBadges({required this.item});
  final QueueItem item;

  @override
  Widget build(BuildContext context) {
    if (!item.isNew && !item.isSilentVariant) return const SizedBox(height: AppSpace.sm);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
      child: Wrap(
        spacing: AppSpace.sm,
        alignment: WrapAlignment.center,
        children: [
          if (item.isNew) const MozhiPill('✨ New word', bg: AppColors.butter, fg: AppColors.orangeDeep),
          if (item.isSilentVariant)
            const MozhiPill(
              'Reading version',
              icon: Icons.menu_book_rounded,
              bg: AppColors.mint,
              fg: AppColors.tealDeep,
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- flashcard (flip + swipe)
class _FlashcardExercise extends StatefulWidget {
  const _FlashcardExercise({required this.item, required this.pack, required this.onAnswer});
  final QueueItem item;
  final LanguagePack pack;
  final AnswerCallback onAnswer;

  @override
  State<_FlashcardExercise> createState() => _FlashcardExerciseState();
}

class _FlashcardExerciseState extends State<_FlashcardExercise> {
  static const _swipeDistance = 110.0;
  bool _flipped = false;
  double _dx = 0;

  void _answer(bool gotIt) {
    HapticFeedback.lightImpact();
    widget.onAnswer(gotIt: gotIt);
  }

  void _dragEnd(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (_dx > _swipeDistance || v > 500) return _answer(true);
    if (_dx < -_swipeDistance || v < -500) return _answer(false);
    setState(() => _dx = 0);
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.item.card;
    final locale = widget.pack.meta.ttsLocale;
    final reduce = AppMotion.reduced(context);
    final lean = (_dx / _swipeDistance).clamp(-1.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.sm, AppSpace.xl - 4, AppSpace.xl - 4),
      child: Column(
        children: [
          _ItemBadges(item: widget.item),
          Expanded(
            child: GestureDetector(
              key: const Key('flashcard'),
              onTap: () => setState(() => _flipped = !_flipped),
              onHorizontalDragUpdate: _flipped ? (d) => setState(() => _dx += d.delta.dx) : null,
              onHorizontalDragEnd: _flipped ? _dragEnd : null,
              child: Transform.translate(
                offset: Offset(_dx, 0),
                child: Transform.rotate(
                  angle: reduce ? 0 : lean * 0.06,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: _flipped ? math.pi : 0),
                          duration: reduce ? Duration.zero : const Duration(milliseconds: 420),
                          curve: Curves.easeInOutCubic,
                          builder: (_, angle, _) {
                            final showBack = angle > math.pi / 2;
                            return Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.0012)
                                ..rotateY(angle),
                              child: showBack
                                  ? Transform(
                                      alignment: Alignment.center,
                                      transform: Matrix4.identity()..rotateY(math.pi),
                                      child: _CardBack(card: card, locale: locale),
                                    )
                                  : _CardFront(card: card, locale: locale),
                            );
                          },
                        ),
                      ),
                      if (lean > 0.15)
                        Positioned(
                          top: AppSpace.lg,
                          left: AppSpace.lg,
                          child: Opacity(
                            opacity: lean,
                            child: const MozhiPill('Got it', bg: AppColors.teal, fg: AppColors.onAccent),
                          ),
                        ),
                      if (lean < -0.15)
                        Positioned(
                          top: AppSpace.lg,
                          right: AppSpace.lg,
                          child: Opacity(
                            opacity: -lean,
                            child: const MozhiPill('Again', bg: AppColors.warn, fg: AppColors.onAccent),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          if (!_flipped)
            Text('Tap the card to see the meaning', style: AppTypography.ui(size: 12.5, color: AppColors.ink2))
          else ...[
            Text(
              'Swipe right if you knew it, left to see it again',
              style: AppTypography.ui(size: 11.5, color: AppColors.ink3),
            ),
            const SizedBox(height: AppSpace.sm),
            Row(
              children: [
                Expanded(
                  child: MozhiButton.ghost(label: 'Again', icon: Icons.replay_rounded, onPressed: () => _answer(false)),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: MozhiButton(label: 'Got it', icon: Icons.check_rounded, onPressed: () => _answer(true)),
                ),
              ],
            ).fadeSlideIn(context, duration: 200.ms, slide: 0),
          ],
        ],
      ),
    );
  }
}

class _CardFront extends StatelessWidget {
  const _CardFront({required this.card, required this.locale});
  final Flashcard card;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final isLetter = card.front.runes.length <= 3;
    return MozhiCard(
      lifted: true,
      radius: AppRadii.xl,
      padding: const EdgeInsets.all(AppSpace.xl - 4),
      child: Stack(
        children: [
          Align(alignment: Alignment.topLeft, child: MozhiPill(card.category)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ScriptText(
                    card.front,
                    size: isLetter ? 110 : 44,
                    color: AppColors.plum,
                    align: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpace.lg + 2),
                // Hidden entirely when audio is unavailable.
                ListenButton(text: card.front, locale: locale, clipPath: card.audioPath),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardBack extends ConsumerWidget {
  const _CardBack({required this.card, required this.locale});
  final Flashcard card;
  final String locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final base = ref.watch(settingsProvider.select((s) => s.baseLang));
    return MozhiCard(
      lifted: true,
      radius: AppRadii.xl,
      padding: const EdgeInsets.all(AppSpace.xl - 4),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: ScriptText(card.front, size: 30, color: AppColors.plum)),
                ListenButton(text: card.front, locale: locale, clipPath: card.audioPath, size: 38, filled: false),
                const SizedBox(width: 6),
                ListenButton(
                  text: card.front,
                  locale: locale,
                  clipPath: card.audioPath,
                  size: 38,
                  filled: false,
                  slow: true,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
            Text(card.roman, style: AppTypography.ui(size: 18, weight: FontWeight.w700)),
            const SizedBox(height: AppSpace.xs),
            ScriptText(card.meaning(base), size: 15, weight: FontWeight.w500, color: AppColors.ink2),
            const Divider(height: AppSpace.xl),
            for (final lang in const ['en', 'hi', 'pa'])
              if (lang != base && (card.meanings[lang] ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 30,
                        child: ScriptText(
                          const {'en': 'EN', 'hi': 'हिं', 'pa': 'ਪੰ'}[lang]!,
                          size: 11,
                          color: AppColors.ink3,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Expanded(child: ScriptText(card.meanings[lang]!, size: 14, weight: FontWeight.w500)),
                    ],
                  ),
                ),
            if (card.note.isNotEmpty) ...[
              const SizedBox(height: AppSpace.sm),
              MozhiCard(
                color: AppColors.sand,
                padding: const EdgeInsets.all(AppSpace.md),
                child: ScriptText(card.note, size: 12.5, weight: FontWeight.w500, color: AppColors.ink2),
              ),
            ],
            for (final ex in card.examples) ...[
              const SizedBox(height: AppSpace.sm),
              ScriptText(ex.target, size: 14),
              Text(ex.en, style: AppTypography.ui(size: 12, color: AppColors.ink3)),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- choice / listening
class _ChoiceExercise extends ConsumerStatefulWidget {
  const _ChoiceExercise({required this.item, required this.pack, required this.onAnswer, this.listening = false});
  final QueueItem item;
  final LanguagePack pack;
  final AnswerCallback onAnswer;
  final bool listening;

  @override
  ConsumerState<_ChoiceExercise> createState() => _ChoiceExerciseState();
}

class _ChoiceExerciseState extends ConsumerState<_ChoiceExercise> {
  late final List<Flashcard> _options;
  Flashcard? _picked;
  bool _audioFailed = false;

  @override
  void initState() {
    super.initState();
    final card = widget.item.card;
    final rnd = math.Random(card.id);
    final meanings = {card.meaning('en')};
    final same = widget.pack.cards.where((c) => c.category == card.category).toList()..shuffle(rnd);
    final rest = widget.pack.cards.where((c) => c.category != card.category).toList()..shuffle(rnd);
    _options = [
      card,
      ...[...same, ...rest].where((c) => c.key != card.key && meanings.add(c.meaning('en'))).take(3),
    ]..shuffle(rnd);
    // Voice independence: no audio available → it's a reading item from the start.
    if (widget.listening) {
      if (!ref.read(audioAvailableProvider)) {
        _audioFailed = true;
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) => _play());
      }
    }
  }

  Future<void> _play() async {
    final ok = await ref
        .read(audioServiceProvider)
        .speak(
          SpeechRequest(
            text: widget.item.card.front,
            locale: widget.pack.meta.ttsLocale,
            clipPath: widget.item.card.audioPath,
          ),
        );
    // If audio can't play, quietly turn this into a reading item.
    if (!ok && mounted) setState(() => _audioFailed = true);
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.item.card;
    final listeningNow = widget.listening && !_audioFailed;
    final showText = !listeningNow || _picked != null;
    final right = _picked == card;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.sm, AppSpace.xl - 4, AppSpace.xl - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ItemBadges(item: widget.item),
          Text(
            listeningNow ? 'Listen — what does it mean?' : 'What does this mean?',
            style: AppTypography.ui(size: 13, weight: FontWeight.w600, color: AppColors.ink3),
          ),
          const SizedBox(height: AppSpace.lg + 2),
          Center(
            child: showText
                ? ScriptText(card.front, size: 40, color: AppColors.plum, align: TextAlign.center)
                : Semantics(
                    button: true,
                    label: 'Play the word again',
                    child: GestureDetector(
                      onTap: _play,
                      child: const KiliMascot(size: 110, mood: KiliMood.listening),
                    ),
                  ),
          ),
          if (listeningNow)
            Center(
              child: TextButton.icon(
                onPressed: _play,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Play again'),
              ),
            ),
          const SizedBox(height: AppSpace.lg + 2),
          Expanded(
            child: ListView(
              children: [
                for (final o in _options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
                    child: AnswerOption(
                      label: o.meaning('en'),
                      state: _picked == null
                          ? OptionState.idle
                          : o == card
                          ? OptionState.right
                          : (o == _picked ? OptionState.almost : OptionState.idle),
                      onTap: _picked != null
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              setState(() => _picked = o);
                            },
                    ),
                  ),
              ],
            ),
          ),
          if (_picked != null)
            MozhiButton(
              label: right ? 'Understood! Next' : 'Almost — it means "${card.meaning('en')}". Next',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => widget.onAnswer(gotIt: right),
            ).fadeSlideIn(context, duration: 200.ms, slide: 0.2),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- tracing (new script letters)
class _TraceExercise extends StatefulWidget {
  const _TraceExercise({required this.item, required this.onAnswer});
  final QueueItem item;
  final AnswerCallback onAnswer;

  @override
  State<_TraceExercise> createState() => _TraceExerciseState();
}

class _TraceExerciseState extends State<_TraceExercise> {
  bool _traced = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.item.card;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.sm, AppSpace.xl - 4, AppSpace.xl - 4),
      child: Column(
        children: [
          _ItemBadges(item: widget.item),
          Text(
            'Trace this letter',
            style: AppTypography.ui(size: 13, weight: FontWeight.w600, color: AppColors.ink3),
          ),
          const SizedBox(height: AppSpace.md),
          Expanded(
            child: Center(
              child: LayoutBuilder(
                builder: (context, c) => TracingPad(
                  glyph: card.front,
                  size: math.min(c.maxWidth, c.maxHeight).clamp(160.0, 320.0),
                  onTraced: () => setState(() => _traced = true),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            '${card.roman} · ${card.meaning('en')}',
            textAlign: TextAlign.center,
            style: AppTypography.ui(weight: FontWeight.w700),
          ),
          if (card.note.isNotEmpty) Text(card.note, style: AppTypography.ui(size: 12, color: AppColors.ink3)),
          const SizedBox(height: AppSpace.md),
          MozhiButton(
            label: _traced ? 'Kollam! Next' : 'Next',
            icon: Icons.arrow_forward_rounded,
            variant: _traced ? MozhiButtonVariant.primary : MozhiButtonVariant.ghost,
            // Never a gate: tracing is encouraged, not required.
            onPressed: () => widget.onAnswer(gotIt: true),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- end states
class _AllCaughtUp extends StatelessWidget {
  const _AllCaughtUp({this.filtered = false, this.trouble = false});
  final bool filtered;
  final bool trouble;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xxl - 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const KiliMascot(size: 130, mood: KiliMood.happy),
            const SizedBox(height: 14),
            Text(trouble ? 'Kili needs a moment' : 'All caught up!', style: AppTypography.display(size: 26)),
            const SizedBox(height: 6),
            Text(
              trouble
                  ? "This set didn't load. Pick any topic and keep going."
                  : filtered
                  ? 'Nothing left here today — nice work.'
                  : 'Nothing due right now. Pick any topic to learn more.',
              textAlign: TextAlign.center,
              style: AppTypography.ui(color: AppColors.ink2),
            ),
            const SizedBox(height: AppSpace.lg + 2),
            MozhiButton(label: 'Browse topics', expand: false, onPressed: () => context.go('/learn')),
            const SizedBox(height: AppSpace.sm),
            TextButton(onPressed: () => context.go('/speak'), child: const Text('Practise speaking instead')),
          ],
        ),
      ),
    ),
  );
}
