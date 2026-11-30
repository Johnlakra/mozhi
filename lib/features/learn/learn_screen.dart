import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../common/widgets/mozhi_widgets.dart';
import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Open topic map — no gatekeepers. Grammar is visible but optional.
class LearnScreen extends ConsumerWidget {
  const LearnScreen({super.key});

  static const _emoji = {
    'Vowel': '🔤',
    'Consonant': '🔡',
    'Chillu': '✒️',
    'Conjunct': '🔗',
    'Sound': '👂',
    'Greeting': '👋',
    'Question': '❓',
    'Pronoun': '🙋',
    'Number': '🔢',
    'Family': '👨‍👩‍👧',
    'Food': '🍲',
    'Verb': '🏃',
    'Time': '🕒',
    'Adjective': '🎨',
    'Place': '📍',
    'Body': '🖐️',
    'Shopping': '🛍️',
    'Travel': '🛺',
    'Sentence': '💬',
    'Grammar': '📘',
  };

  static const _groups = <String, List<String>>{
    'Survival first': ['Greeting', 'Question', 'Pronoun', 'Number', 'Sentence'],
    'Everyday life': ['Food', 'Family', 'Verb', 'Time', 'Adjective', 'Place', 'Body', 'Shopping', 'Travel'],
    'Read the script': ['Vowel', 'Consonant', 'Chillu', 'Conjunct', 'Sound'],
    'When you\'re ready': ['Grammar'],
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pack = ref.watch(activePackProvider);
    final learning = ref.watch(learningProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Learn')),
      body: pack.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load the pack: $e')),
        data: (p) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            for (final group in _groups.entries) ...[
              SectionLabel(group.key),
              for (final cat in group.value.where(p.categories.contains))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Builder(
                    builder: (context) {
                      final cards = p.inCategory(cat);
                      final known = learning.knownCount(cards);
                      final optional = cat == 'Grammar';
                      return MozhiCard(
                        onTap: () => context.push('/review?cat=${Uri.encodeComponent(cat)}'),
                        color: optional ? AppColors.lavenderWash : null,
                        child: Row(
                          children: [
                            Text(_emoji[cat] ?? '📚', style: const TextStyle(fontSize: 24)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(_label(cat), style: AppTypography.ui(weight: FontWeight.w700)),
                                      if (optional) ...[const SizedBox(width: 8), const MozhiPill('OPTIONAL')],
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  optional
                                      ? Text(
                                          'Patterns make sense once you can talk',
                                          style: AppTypography.ui(size: 11.5, color: AppColors.ink3),
                                        )
                                      : MozhiBar(value: cards.isEmpty ? 0 : known / cards.length),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text('$known/${cards.length}', style: AppTypography.ui(size: 12, color: AppColors.ink3)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  static String _label(String cat) => switch (cat) {
    'Greeting' => 'Greetings & basics',
    'Question' => 'Question words',
    'Pronoun' => 'People words',
    'Number' => 'Numbers',
    'Sentence' => 'Everyday sentences',
    'Food' => 'Food & drink',
    'Verb' => 'Doing words',
    'Time' => 'Time & days',
    'Adjective' => 'Describing words',
    'Place' => 'Places & directions',
    'Vowel' => 'Vowels',
    'Consonant' => 'Consonants',
    'Chillu' => 'Final letters (chillu)',
    'Conjunct' => 'Joined letters',
    'Sound' => 'Tricky sounds',
    'Grammar' => 'Grammar patterns',
    _ => cat,
  };
}
