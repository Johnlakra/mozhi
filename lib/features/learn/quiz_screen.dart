import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/services/audio/audio_service.dart';
import '../../core/services/haptics.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/flashcard.dart';
import 'learn_providers.dart';
import 'quiz_builder.dart';
import 'widgets/answer_option.dart';

typedef QuizAnswer = void Function({required bool correct});

/// 12 · Quick quiz — MCQ, match and fill-in; "listen" questions only when
/// audio is available (and they fall back to reading if playback fails).
/// Skippable at any point: the quiz is a check-in, not a gate.
class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key, this.filter});

  /// null = the lesson just finished; `cat:` / `tag:` = a topic.
  final String? filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = quizSessionProvider(filter);
    ref.listen(provider.select((s) => s.done), (was, done) {
      if (done && was != true) context.pushReplacement('/complete');
    });
    final quiz = ref.watch(provider);
    final pack = ref.watch(activePackProvider);
    final q = quiz.current;

    void finish() => context.pushReplacement('/complete');

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.calmGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.sm, AppSpace.xs, AppSpace.sm, AppSpace.sm),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Close',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => context.canPop() ? context.pop() : context.go('/learn'),
                    ),
                    Expanded(
                      child: MozhiBar(value: quiz.progress, gradient: AppColors.dreamGradient),
                    ),
                    TextButton(onPressed: finish, child: const Text('Skip')),
                  ],
                ),
              ),
              Expanded(
                child: switch (q) {
                  final QuizQuestion q => AnimatedSwitcher(
                    duration: AppMotion.of(context, AppMotion.medium),
                    child: KeyedSubtree(
                      key: ValueKey(quiz.index),
                      child: _QuestionView(
                        question: q,
                        ttsLocale: pack.valueOrNull?.meta.ttsLocale ?? 'ml-IN',
                        onAnswer: ({required correct}) => ref.read(provider.notifier).answer(correct: correct),
                      ),
                    ),
                  ),
                  null when pack.isLoading => const Center(child: CircularProgressIndicator()),
                  null => _NoQuiz(onContinue: finish),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({required this.question, required this.ttsLocale, required this.onAnswer});
  final QuizQuestion question;
  final String ttsLocale;
  final QuizAnswer onAnswer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpace.xl - 4, AppSpace.sm, AppSpace.xl - 4, AppSpace.xl - 4),
    child: switch (question) {
      final ListenQuestion q => _ChoiceView(question: q, onAnswer: onAnswer, listenLocale: ttsLocale),
      final McqQuestion q => _ChoiceView(question: q, onAnswer: onAnswer),
      final MatchQuestion q => _MatchView(question: q, onAnswer: onAnswer),
      final FillInQuestion q => _FillInView(question: q, onAnswer: onAnswer),
    },
  );
}

class _Prompt extends StatelessWidget {
  const _Prompt(this.kind, this.text);
  final String kind;
  final String text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      MozhiPill(kind),
      const SizedBox(height: AppSpace.sm),
      Text(text, style: AppTypography.display(size: 22)),
      const SizedBox(height: AppSpace.md),
    ],
  );
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.correct, required this.onAnswer, this.almost});
  final bool correct;
  final QuizAnswer onAnswer;
  final String? almost;

  @override
  Widget build(BuildContext context) => MozhiButton(
    label: correct ? 'Understood! Next' : (almost ?? 'Almost — good try. Next'),
    icon: Icons.arrow_forward_rounded,
    onPressed: () => onAnswer(correct: correct),
  ).fadeSlideIn(context, duration: 200.ms, slide: 0.2);
}

// ---------------------------------------------------------------- MCQ / listen
class _ChoiceView extends ConsumerStatefulWidget {
  const _ChoiceView({required this.question, required this.onAnswer, this.listenLocale});
  final McqQuestion question;
  final QuizAnswer onAnswer;

  /// Non-null → a "listen" question.
  final String? listenLocale;

  @override
  ConsumerState<_ChoiceView> createState() => _ChoiceViewState();
}

class _ChoiceViewState extends ConsumerState<_ChoiceView> {
  Flashcard? _picked;
  late bool _listening = widget.listenLocale != null && ref.read(audioAvailableProvider);

  @override
  void initState() {
    super.initState();
    if (_listening) WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  Future<void> _play() async {
    final card = widget.question.card;
    final ok = await ref
        .read(audioServiceProvider)
        .speak(SpeechRequest(text: card.front, locale: widget.listenLocale!, clipPath: card.audioPath));
    // Degrade gracefully: no audio → read it instead.
    if (!ok && mounted) setState(() => _listening = false);
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.question.card;
    final right = _picked == card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Prompt(_listening ? 'LISTEN' : 'PICK THE MEANING', _listening ? 'What did you hear?' : 'What does this mean?'),
        Center(
          child: _listening && _picked == null
              ? Column(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Play the word again',
                      child: GestureDetector(
                        onTap: _play,
                        child: const KiliMascot(size: 96, mood: KiliMood.listening),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _play,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Play again'),
                    ),
                  ],
                )
              : ScriptText(card.front, size: 40, color: AppColors.plum, align: TextAlign.center),
        ),
        const SizedBox(height: AppSpace.lg),
        Expanded(
          child: ListView(
            children: [
              for (final o in widget.question.options)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
                  child: AnswerOption(
                    label: o.meaning('en'),
                    state: _picked == null
                        ? OptionState.idle
                        : (o == card ? OptionState.right : (o == _picked ? OptionState.almost : OptionState.idle)),
                    onTap: _picked != null
                        ? null
                        : () {
                            final h = Haptics.of(context);
                            o == card ? h.light() : h.selection();
                            setState(() => _picked = o);
                          },
                  ),
                ),
            ],
          ),
        ),
        if (_picked != null)
          _NextButton(
            correct: right,
            onAnswer: widget.onAnswer,
            almost: 'Almost — it means "${card.meaning('en')}". Next',
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- match
class _MatchView extends StatefulWidget {
  const _MatchView({required this.question, required this.onAnswer});
  final MatchQuestion question;
  final QuizAnswer onAnswer;

  @override
  State<_MatchView> createState() => _MatchViewState();
}

class _MatchViewState extends State<_MatchView> {
  late final List<Flashcard> _right = [...widget.question.cards]..shuffle(math.Random(widget.question.card.id));
  final Set<Flashcard> _matched = {};
  Flashcard? _left;
  Flashcard? _miss;
  int _misses = 0;

  void _tapRight(Flashcard c) {
    final left = _left;
    if (left == null || _matched.contains(c)) return;
    setState(() {
      if (left == c) {
        Haptics.of(context).light();
        _matched.add(c);
        _miss = null;
      } else {
        _misses++;
        _miss = c;
      }
      _left = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cards = widget.question.cards;
    final done = _matched.length == cards.length;
    OptionState stateOf(Flashcard c, {required bool left}) {
      if (_matched.contains(c)) return OptionState.right;
      if (left && _left == c) return OptionState.almost;
      if (!left && _miss == c) return OptionState.almost;
      return OptionState.idle;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Prompt('MATCH', 'Match each word to its meaning'),
        Expanded(
          child: SingleChildScrollView(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      for (final c in cards)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
                          child: AnswerOption(
                            label: c.front,
                            script: true,
                            state: stateOf(c, left: true),
                            onTap: _matched.contains(c) ? null : () => setState(() => _left = c),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm + 2),
                Expanded(
                  child: Column(
                    children: [
                      for (final c in _right)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
                          child: AnswerOption(
                            label: c.meaning('en'),
                            state: stateOf(c, left: false),
                            onTap: _matched.contains(c) ? null : () => _tapRight(c),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!done)
          Text(
            _left == null ? 'Tap a word, then its meaning' : 'Now tap its meaning',
            textAlign: TextAlign.center,
            style: AppTypography.ui(size: 12, color: AppColors.ink3),
          )
        else
          _NextButton(correct: _misses <= 1, onAnswer: widget.onAnswer, almost: 'All matched — nice work! Next'),
      ],
    );
  }
}

// ---------------------------------------------------------------- fill-in
class _FillInView extends StatefulWidget {
  const _FillInView({required this.question, required this.onAnswer});
  final FillInQuestion question;
  final QuizAnswer onAnswer;

  @override
  State<_FillInView> createState() => _FillInViewState();
}

class _FillInViewState extends State<_FillInView> {
  Flashcard? _picked;

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final right = _picked == q.card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Prompt('FILL IN', 'Which word fits the gap?'),
        MozhiCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScriptText(
                '${q.before}${_picked?.front ?? ' ____ '}${q.after}',
                size: 22,
                color: _picked == null ? AppColors.plum : (right ? AppColors.tealDeep : AppColors.orangeDeep),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(q.en, style: AppTypography.ui(size: 12.5, color: AppColors.ink3)),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Expanded(
          child: ListView(
            children: [
              for (final o in q.options)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.sm + 2),
                  child: AnswerOption(
                    label: o.front,
                    script: true,
                    state: _picked == null
                        ? OptionState.idle
                        : (o == q.card ? OptionState.right : (o == _picked ? OptionState.almost : OptionState.idle)),
                    onTap: _picked != null
                        ? null
                        : () {
                            final h = Haptics.of(context);
                            o == q.card ? h.light() : h.selection();
                            setState(() => _picked = o);
                          },
                  ),
                ),
            ],
          ),
        ),
        if (_picked != null)
          _NextButton(
            correct: right,
            onAnswer: widget.onAnswer,
            almost: 'Almost — it was ${q.card.front} (${q.card.roman}). Next',
          ),
      ],
    );
  }
}

class _NoQuiz extends StatelessWidget {
  const _NoQuiz({required this.onContinue});
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const KiliMascot(size: 110, mood: KiliMood.happy),
          const SizedBox(height: AppSpace.md),
          Text(
            'Learn a few words first and Kili will quiz you on them.',
            textAlign: TextAlign.center,
            style: AppTypography.ui(color: AppColors.ink2),
          ),
          const SizedBox(height: AppSpace.md),
          MozhiButton(label: 'Continue', expand: false, onPressed: onContinue),
        ],
      ),
    ),
  );
}
