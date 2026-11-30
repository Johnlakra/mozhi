import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/flashcard.dart';

/// Speak from day one. Open immediately, never gated.
///
/// Scaffold behavior (works with no mic, no network, voice off):
///   listen (optional) → say it out loud → self-rate "I said it".
/// Phase 5 (@mozhi-speak-coach) adds: record → ASR (Sarvam/Bhashini/on-device)
/// → encouraging score, with this self-rate path kept as the fallback.
class SpeakScreen extends ConsumerStatefulWidget {
  const SpeakScreen({super.key});

  @override
  ConsumerState<SpeakScreen> createState() => _SpeakScreenState();
}

class _SpeakScreenState extends ConsumerState<SpeakScreen> {
  int _i = 0;
  int _said = 0;
  bool _showRoleplay = false;

  List<Flashcard> _phrases(List<Flashcard> all) {
    final s = all
        .where(
          (c) =>
              c.category == 'Sentence' ||
              c.category == 'Greeting' ||
              c.category == 'Shopping' ||
              c.category == 'Travel',
        )
        .toList();
    s.sort((a, b) => a.freqRank.compareTo(b.freqRank));
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final pack = ref.watch(activePackProvider).valueOrNull;
    if (pack == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final phrases = _phrases(pack.cards);
    final card = phrases[_i % phrases.length];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Speak'),
        actions: [
          TextButton(
            onPressed: () => setState(() => _showRoleplay = !_showRoleplay),
            child: Text(_showRoleplay ? 'Practice' : 'Role-play ☕'),
          ),
        ],
      ),
      body: _showRoleplay ? const _RolePlay() : _practice(card, pack.meta.ttsLocale, phrases.length),
    );
  }

  Widget _practice(Flashcard card, String locale, int total) {
    final voice = ref.watch(voiceEnabledProvider);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.paper, AppColors.tealTint],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('Say this out loud', style: AppTypography.ui(size: 13, color: AppColors.ink3)),
            const SizedBox(height: 10),
            const KiliMascot(size: 96, mood: KiliMood.listening),
            const SizedBox(height: 14),
            ScriptText(card.front, size: 34, color: AppColors.plum, align: TextAlign.center),
            const SizedBox(height: 6),
            Text(card.roman, style: AppTypography.ui(size: 16, weight: FontWeight.w700)),
            Text(card.meaning('en'), style: AppTypography.ui(color: AppColors.ink2)),
            const SizedBox(height: 18),
            if (voice)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ListenButton(text: card.front, locale: locale, clipPath: card.audioPath),
                  const SizedBox(width: 12),
                  ListenButton(text: card.front, locale: locale, clipPath: card.audioPath, slow: true, filled: false),
                ],
              )
            else
              Text(
                'Voice is off — read it aloud from the script.',
                style: AppTypography.ui(size: 12.5, color: AppColors.ink3),
              ),
            const Spacer(),
            MozhiCard(
              color: AppColors.okTint,
              borderColor: AppColors.okLine,
              child: Row(
                children: [
                  const Text('💡', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Don't worry about perfect. If a local would understand you, that's a win.",
                      style: AppTypography.ui(size: 12.5, color: AppColors.tealDeep),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: () => setState(() => _i++), child: const Text('Skip')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.teal),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('I said it!'),
                    onPressed: () async {
                      HapticFeedback.lightImpact();
                      await ref.read(learningProvider.notifier).recordSpoken();
                      setState(() {
                        _said++;
                        _i++;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Said $_said today', style: AppTypography.ui(size: 12, color: AppColors.ink3)),
          ],
        ),
      ),
    );
  }
}

/// Scripted role-play. Pick a reply (tap) — speaking is encouraged, never required.
class _RolePlay extends ConsumerStatefulWidget {
  const _RolePlay();

  @override
  ConsumerState<_RolePlay> createState() => _RolePlayState();
}

class _Turn {
  const _Turn(this.kili, this.kiliEn, this.options);
  final String kili;
  final String kiliEn;
  final List<(String ml, String en, bool good)> options;
}

class _RolePlayState extends ConsumerState<_RolePlay> {
  static const _script = <_Turn>[
    _Turn('നമസ്കാരം! എന്ത് വേണം?', 'Hello! What would you like?', [
      ('ഒരു ചായ വേണം', 'One tea, please', true),
      ('എനിക്ക് അറിയില്ല', "I don't know", false),
    ]),
    _Turn('ശരി. പാൽ വേണോ?', 'Okay. With milk?', [
      ('വേണം, നന്ദി', 'Yes, thanks', true),
      ('വേണ്ട', "No, don't want", true),
    ]),
    _Turn('ഇതാ ചായ!', "Here's your tea!", [('എത്രയാ?', 'How much?', true), ('നന്ദി!', 'Thank you!', true)]),
    _Turn('പത്ത് രൂപ.', 'Ten rupees.', [('ശരി, നന്ദി!', 'Okay, thank you!', true)]),
  ];

  final List<(bool me, String ml, String en)> _log = [];
  int _turn = 0;

  @override
  void initState() {
    super.initState();
    _log.add((false, _script[0].kili, _script[0].kiliEn));
  }

  void _reply((String, String, bool) o) {
    setState(() {
      _log.add((true, o.$1, o.$2));
      _turn++;
      if (_turn < _script.length) _log.add((false, _script[_turn].kili, _script[_turn].kiliEn));
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(activePackProvider).valueOrNull?.meta.ttsLocale ?? 'ml-IN';
    final done = _turn >= _script.length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text('☕ At the tea shop', style: AppTypography.display(size: 20)),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              for (final m in _log)
                Align(
                  alignment: m.$1 ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      gradient: m.$1 ? AppColors.warmGradient : null,
                      color: m.$1 ? null : AppColors.lavender,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: ScriptText(m.$2, size: 15, color: m.$1 ? AppColors.onAccent : AppColors.plum),
                            ),
                            if (!m.$1) ...[
                              const SizedBox(width: 6),
                              ListenButton(text: m.$2, locale: locale, size: 28, filled: false),
                            ],
                          ],
                        ),
                        Text(
                          m.$3,
                          style: AppTypography.ui(size: 11, color: m.$1 ? AppColors.onAccentMuted : AppColors.ink3),
                        ),
                      ],
                    ),
                  ).fadeSlideIn(context, duration: 250.ms, slide: 0.15),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: done
              ? Column(
                  children: [
                    Text(
                      'Kollam! You ordered tea in Malayalam. ☕',
                      style: AppTypography.ui(weight: FontWeight.w700, color: AppColors.tealDeep),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => setState(() {
                        _log
                          ..clear()
                          ..add((false, _script[0].kili, _script[0].kiliEn));
                        _turn = 0;
                      }),
                      child: const Text('Play again'),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Your reply — say it, then tap', style: AppTypography.ui(size: 12, color: AppColors.ink3)),
                    const SizedBox(height: 8),
                    for (final o in _script[_turn].options)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: MozhiCard(
                          onTap: () => _reply(o),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(child: ScriptText(o.$1, size: 15)),
                              Text(o.$2, style: AppTypography.ui(size: 11.5, color: AppColors.ink3)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
