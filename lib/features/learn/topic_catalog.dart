/// Friendly names, emoji and grouping for pack categories. Pure data — any
/// category a pack introduces that is not listed here still shows up (under
/// "More to explore") with its raw name.
abstract final class TopicCatalog {
  static const emoji = {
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

  static const groups = <String, List<String>>{
    'Survival first': ['Greeting', 'Question', 'Pronoun', 'Number', 'Sentence'],
    'Everyday life': ['Food', 'Family', 'Verb', 'Time', 'Adjective', 'Place', 'Body', 'Shopping', 'Travel'],
    'Read the script': ['Vowel', 'Consonant', 'Chillu', 'Conjunct', 'Sound'],
    "When you're ready": ['Grammar'],
  };

  static const otherGroup = 'More to explore';

  /// Grammar is visible but never required.
  static bool isOptional(String category) => category.toLowerCase() == 'grammar';

  static String emojiFor(String category) => emoji[category] ?? '📚';

  static String label(String category) => switch (category) {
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
    _ => category,
  };
}
