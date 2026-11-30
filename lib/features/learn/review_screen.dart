import 'dart:math' as math;

import 'package:confetti/confetti.dart';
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
import '../../data/srs/fsrs.dart';
import '../../data/srs/review_queue.dart';

/// The core learn loop. Works fully offline with voice off:
/// the queue never contains audio-required items when voice is disabled,
/// and a listening item whose audio fails degrades to a reading item in place.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, this.filter});

  /// null = daily mix, `cat:<Category>` or `tag:<tag>`.
  final String? filter;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  List<QueueItem>? _items;
  int _i = 0;
  int _newLearned = 0;
  int _correct = 0;
  int _xpStart = 0;

  @override
  void initState() {
    super.initState();
    _xpStart = ref.read(learningProvider).xp;
    ref.read(sessionProvider(widget.filter).future).then((items) {
      if (mounted) setState(() => _items = items.take(20).toList());
    });
  }

  Future<void> _rate(Flashcard card, Rating rating, {required bool isNew}) async {
    HapticFeedback.lightImpact();
    await ref.read(learningProvider.notifier).rate(card, rating);
    if (!mounted) return;
    setState(() {
      if (rating != Rating.again) {
        _correct++;
        if (isNew) _newLearned++;
      }
      _i++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final pack = ref.watch(activePackProvider).valueOrNull;
    if (items == null || pack == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (items.isEmpty) return _AllCaughtUp(filtered: widget.filter != null);
    if (_i >= items.length) {
      return LessonComplete(
        xp: ref.watch(learningProvider).xp - _xpStart,
        newWords: _newLearned,
        accuracy: items.isEmpty ? 1 : _correct / items.length,
        streak: ref.watch(learningProvider).streak,
      );
    }

    final item = items[_i];
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.calmGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 20, 8),
                child: Row(
                  children: [
                    IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.pop()),
                    Expanded(child: MozhiBar(value: _i / items.length)),
                    const SizedBox(width: 12),
                    Text(
                      '${_i + 1}/${items.length}',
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
                    key: ValueKey('${item.card.key}-$_i'),
                    child: switch (item.exercise) {
                      ExerciseType.multipleChoice => _ChoiceExercise(item: item, pack: pack, onDone: _rate),
                      ExerciseType.listening => _ChoiceExercise(item: item, pack: pack, onDone: _rate, listening: true),
                      _ => _FlashcardExercise(item: item, pack: pack, onDone: _rate),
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

typedef RateCallback = Future<void> Function(Flashcard card, Rating rating, {required bool isNew});

// ---------------------------------------------------------------- flashcard
class _FlashcardExercise extends ConsumerStatefulWidget {
  const _FlashcardExercise({required this.item, required this.pack, required this.onDone});
  final QueueItem item;
  final LanguagePack pack;
  final RateCallback onDone;

  @override
  ConsumerState<_FlashcardExercise> createState() => _FlashcardExerciseState();
}

class _FlashcardExerciseState extends ConsumerState<_FlashcardExercise> {
  bool _flipped = false;

  @override
  Widget build(BuildContext context) {
    final card = widget.item.card;
    final locale = widget.pack.meta.ttsLocale;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        children: [
          if (widget.item.isNew)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                '✨ New word',
                style: AppTypography.ui(size: 12, weight: FontWeight.w700, color: AppColors.orangeDeep),
              ),
            ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _flipped = !_flipped),
              onHorizontalDragEnd: !_flipped
                  ? null
                  : (d) {
                      final v = d.primaryVelocity ?? 0;
                      if (v > 300) widget.onDone(card, Rating.good, isNew: widget.item.isNew);
                      if (v < -300) widget.onDone(card, Rating.again, isNew: widget.item.isNew);
                    },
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
          ),
          const SizedBox(height: 16),
          if (!_flipped)
            Text('Tap the card to see the meaning', style: AppTypography.ui(size: 12.5, color: AppColors.ink2))
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => widget.onDone(card, Rating.again, isNew: widget.item.isNew),
                    child: const Text('😕 Again'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.teal),
                    onPressed: () => widget.onDone(card, Rating.good, isNew: widget.item.isNew),
                    child: const Text('😃 Got it'),
                  ),
                ),
              ],
            ).fadeSlideIn(context, duration: 200.ms, slide: 0),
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
      padding: const EdgeInsets.all(20),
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
                const SizedBox(height: 18),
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
      padding: const EdgeInsets.all(20),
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
            const SizedBox(height: 4),
            Text(card.roman, style: AppTypography.ui(size: 18, weight: FontWeight.w700)),
            const SizedBox(height: 4),
            ScriptText(card.meaning(base), size: 15, weight: FontWeight.w500, color: AppColors.ink2),
            const Divider(height: 24),
            for (final lang in const ['hi', 'pa'])
              if ((card.meanings[lang] ?? '').isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 30,
                        child: ScriptText(
                          lang == 'hi' ? 'हिं' : 'ਪੰ',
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
              const SizedBox(height: 8),
              MozhiCard(
                color: AppColors.sand,
                padding: const EdgeInsets.all(12),
                child: ScriptText(card.note, size: 12.5, weight: FontWeight.w500, color: AppColors.ink2),
              ),
            ],
            for (final ex in card.examples) ...[
              const SizedBox(height: 8),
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
  const _ChoiceExercise({required this.item, required this.pack, required this.onDone, this.listening = false});
  final QueueItem item;
  final LanguagePack pack;
  final RateCallback onDone;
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
    final pool = widget.pack.cards.where((c) => c.category == card.category && c.key != card.key).toList()
      ..shuffle(rnd);
    final extra = widget.pack.cards.where((c) => c.key != card.key && !pool.contains(c)).toList()..shuffle(rnd);
    _options = [card, ...pool.take(3), ...extra.take(math.max(0, 3 - pool.length))]..shuffle(rnd);
    if (widget.listening) WidgetsBinding.instance.addPostFrameCallback((_) => _play());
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
    // Voice independence: if audio can't play, quietly turn this into a reading item.
    if (!ok && mounted) setState(() => _audioFailed = true);
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.item.card;
    final showText = !widget.listening || _audioFailed || _picked != null;
    final right = _picked == card;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.listening && !_audioFailed ? 'Listen — what does it mean?' : 'What does this mean?',
            style: AppTypography.ui(size: 13, weight: FontWeight.w600, color: AppColors.ink3),
          ),
          const SizedBox(height: 18),
          Center(
            child: showText
                ? ScriptText(card.front, size: 40, color: AppColors.plum, align: TextAlign.center)
                : GestureDetector(
                    onTap: _play,
                    child: const KiliMascot(size: 110, mood: KiliMood.happy),
                  ),
          ),
          if (widget.listening && !_audioFailed)
            Center(
              child: TextButton.icon(
                onPressed: _play,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Play again'),
              ),
            ),
          const SizedBox(height: 18),
          for (final o in _options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MozhiCard(
                onTap: _picked != null
                    ? null
                    : () {
                        setState(() => _picked = o);
                        HapticFeedback.selectionClick();
                      },
                borderColor: _picked == null
                    ? null
                    : o == card
                    ? AppColors.ok
                    : (o == _picked ? AppColors.warn : null),
                color: _picked != null && o == card ? AppColors.okTint : null,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(o.meaning('en'), style: AppTypography.ui(weight: FontWeight.w600)),
                    ),
                    if (_picked != null && o == card) const Icon(Icons.check_circle_rounded, color: AppColors.ok),
                  ],
                ),
              ),
            ),
          const Spacer(),
          if (_picked != null)
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: right ? AppColors.teal : AppColors.orange),
              onPressed: () => widget.onDone(card, right ? Rating.good : Rating.again, isNew: widget.item.isNew),
              child: Text(right ? 'Understood! Next →' : 'Almost — it was "${card.meaning('en')}". Next →'),
            ).fadeSlideIn(context, duration: 200.ms, slide: 0.2),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- end states
class LessonComplete extends StatefulWidget {
  const LessonComplete({
    super.key,
    required this.xp,
    required this.newWords,
    required this.accuracy,
    required this.streak,
  });
  final int xp;
  final int newWords;
  final double accuracy;
  final int streak;

  @override
  State<LessonComplete> createState() => _LessonCompleteState();
}

class _LessonCompleteState extends State<LessonComplete> {
  late final ConfettiController _confetti = ConfettiController(duration: const Duration(seconds: 2));

  @override
  void initState() {
    super.initState();
    HapticFeedback.mediumImpact();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) _confetti.play();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.calmGradient),
        child: SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                  colors: const [AppColors.orange, AppColors.coral, AppColors.purple, AppColors.teal, AppColors.yellow],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Spacer(),
                    const KiliMascot(size: 150, mood: KiliMood.celebrate),
                    const SizedBox(height: 16),
                    Text('കൊള്ളാം! Kollam!', style: AppTypography.display(size: 32)),
                    const SizedBox(height: 6),
                    Text(
                      widget.newWords > 0
                          ? 'You can now use ${widget.newWords} new words.'
                          : 'Your memory just got stronger.',
                      style: AppTypography.ui(color: AppColors.ink2),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        _Stat('+${widget.xp}', 'XP', AppColors.orangeDeep),
                        const SizedBox(width: 10),
                        _Stat('${(widget.accuracy * 100).round()}%', 'understood', AppColors.tealDeep),
                        const SizedBox(width: 10),
                        _Stat('🔥${widget.streak}', 'streak', AppColors.coral),
                      ],
                    ),
                    const Spacer(),
                    FilledButton(onPressed: () => context.go('/home'), child: const Text('Continue')),
                    const SizedBox(height: 8),
                    TextButton(onPressed: () => context.go('/speak'), child: const Text('Say them out loud 🎤')),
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

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, this.color);
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MozhiCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Text(value, style: AppTypography.display(size: 24, color: color)),
          Text(label, style: AppTypography.ui(size: 11, color: AppColors.ink3)),
        ],
      ),
    ),
  );
}

class _AllCaughtUp extends StatelessWidget {
  const _AllCaughtUp({this.filtered = false});
  final bool filtered;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const KiliMascot(size: 130, mood: KiliMood.happy),
            const SizedBox(height: 14),
            Text('All caught up!', style: AppTypography.display(size: 26)),
            const SizedBox(height: 6),
            Text(
              filtered
                  ? 'Nothing left here today — nice work.'
                  : 'Nothing due right now. Pick any topic to learn more.',
              textAlign: TextAlign.center,
              style: AppTypography.ui(color: AppColors.ink2),
            ),
            const SizedBox(height: 18),
            FilledButton(onPressed: () => context.go('/learn'), child: const Text('Browse topics')),
          ],
        ),
      ),
    ),
  );
}
