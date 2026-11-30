import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/kili_mascot.dart';
import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/repositories/pack_repository.dart';
import '../../data/repositories/settings_store.dart';

/// Welcome → choose language → why + interests → daily goal → Home.
/// Under a minute to the first card; no account required.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;
  String _pack = 'ml-core';
  String? _reason = 'travel';
  final Set<String> _interests = {'food'};
  DailyGoal _goal = DailyGoal.regular;
  final _name = TextEditingController();

  static const _reasons = {
    'travel': ('✈️', 'Travel Kerala'),
    'family': ('❤️', 'Family & love'),
    'work': ('💼', 'Work'),
    'culture': ('🎬', 'Movies & culture'),
    'faith': ('🙏', 'Faith & community'),
    'fun': ('🧠', 'Just for fun'),
  };
  static const _interestOptions = {
    'food': '🍲 Food',
    'travel': '🛺 Getting around',
    'family': '👨‍👩‍👧 Family',
    'shopping': '🛍️ Shopping',
    'movies': '🎬 Movies',
    'music': '🎵 Music',
  };

  void _next() {
    if (_index < 3) {
      _page.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    await ref.read(settingsProvider.notifier).update(
          (s) => s.copyWith(
            onboarded: true,
            packId: _pack,
            reason: _reason,
            interests: _interests,
            goal: _goal,
            name: _name.text.trim().isEmpty ? s.name : _name.text.trim(),
          ),
        );
    if (mounted) context.go('/home');
  }

  @override
  void dispose() {
    _page.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.calmGradient),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    for (var i = 0; i < 4; i++)
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          height: 5,
                          decoration: BoxDecoration(
                            color: i <= _index ? AppColors.orange : AppColors.line,
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _page,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) => setState(() => _index = i),
                  children: [_welcome(), _language(), _why(), _goalPage()],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: FilledButton(
                  onPressed: _next,
                  child: Text(switch (_index) { 0 => 'Get started', 3 => 'Start learning', _ => 'Continue' }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _welcome() => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const KiliMascot(size: 170, mood: KiliMood.happy).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 20),
            Text("Hi, I'm Kili!\nLet's talk.", textAlign: TextAlign.center, style: AppTypography.display(size: 34)),
            const SizedBox(height: 12),
            Text(
              'Learn to be understood — the most useful words first, speaking from day one, grammar only when you want it.',
              textAlign: TextAlign.center,
              style: AppTypography.ui(color: AppColors.ink2),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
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

  Widget _language() => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('What do you want to learn?', style: AppTypography.display(size: 26)),
          const SizedBox(height: 16),
          for (final p in packCatalog)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MozhiCard(
                onTap: p.isBundled ? () => setState(() => _pack = p.id) : null,
                borderColor: _pack == p.id ? AppColors.orange : null,
                color: _pack == p.id ? const Color(0xFFFFF8F2) : null,
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: p.isBundled ? AppColors.warmGradient : null,
                        color: p.isBundled ? null : AppColors.lavender,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ScriptText(p.glyph, size: 22, color: p.isBundled ? Colors.white : AppColors.purpleDeep),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name, style: AppTypography.ui(size: 15, weight: FontWeight.w700)),
                          Text(
                            p.isBundled ? 'Ready · ${p.words} cards' : 'Download pack · ${p.sizeMB.toStringAsFixed(0)} MB',
                            style: AppTypography.ui(size: 12, color: AppColors.ink3),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      p.isBundled ? (_pack == p.id ? Icons.radio_button_checked : Icons.radio_button_off) : Icons.download_rounded,
                      color: p.isBundled ? AppColors.orange : AppColors.ink3,
                    ),
                  ],
                ),
              ),
            ),
        ],
      );

  Widget _why() => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Why are you learning?', style: AppTypography.display(size: 26)),
          Text("We'll teach the words you'll actually use.", style: AppTypography.ui(color: AppColors.ink2)),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.6,
            children: [
              for (final e in _reasons.entries)
                MozhiCard(
                  onTap: () => setState(() => _reason = e.key),
                  borderColor: _reason == e.key ? AppColors.orange : null,
                  color: _reason == e.key ? const Color(0xFFFFF8F2) : null,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(e.value.$1, style: const TextStyle(fontSize: 24)),
                      const SizedBox(height: 4),
                      Text(e.value.$2, textAlign: TextAlign.center, style: AppTypography.ui(size: 12.5, weight: FontWeight.w600)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text('Pick what you love', style: AppTypography.display(size: 20)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in _interestOptions.entries)
                FilterChip(
                  label: Text(e.value),
                  selected: _interests.contains(e.key),
                  selectedColor: AppColors.peach,
                  onSelected: (on) => setState(() => on ? _interests.add(e.key) : _interests.remove(e.key)),
                ),
            ],
          ),
        ],
      );

  Widget _goalPage() => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('A gentle daily goal', style: AppTypography.display(size: 26)),
          Text('You can change this any time.', style: AppTypography.ui(color: AppColors.ink2)),
          const SizedBox(height: 16),
          for (final g in DailyGoal.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MozhiCard(
                onTap: () => setState(() => _goal = g),
                borderColor: _goal == g ? AppColors.teal : null,
                color: _goal == g ? const Color(0xFFF1F8F6) : null,
                child: Row(
                  children: [
                    Text(g.emoji, style: const TextStyle(fontSize: 26)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.label, style: AppTypography.ui(size: 15, weight: FontWeight.w700)),
                          Text(g.blurb, style: AppTypography.ui(size: 12, color: AppColors.ink3)),
                        ],
                      ),
                    ),
                    if (g == DailyGoal.regular) const Pill('Popular', bg: AppColors.mint, fg: AppColors.tealDeep),
                  ],
                ),
              ),
            ),
        ],
      );
}
