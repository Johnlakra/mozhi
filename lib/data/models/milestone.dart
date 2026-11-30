import 'package:flutter/foundation.dart';

/// A real-world ability ("order food") instead of an abstract level.
/// Progress = share of cards carrying [tag] that the learner knows.
/// Milestones are soft-locked: jumpable, never hard gates.
@immutable
class Milestone {
  const Milestone({
    required this.id,
    required this.title,
    required this.emoji,
    required this.tag,
  });

  final String id;
  final String title;
  final String emoji;
  final String tag;
}

const defaultMilestones = <Milestone>[
  Milestone(id: 'greet', title: 'Greet & introduce yourself', emoji: '👋', tag: 'milestone:greet'),
  Milestone(id: 'numbers', title: 'Count & handle money', emoji: '🔢', tag: 'milestone:numbers'),
  Milestone(id: 'food', title: 'Order food & drink', emoji: '🍽️', tag: 'milestone:food'),
  Milestone(id: 'travel', title: 'Take an auto or bus', emoji: '🛺', tag: 'milestone:travel'),
  Milestone(id: 'shop', title: 'Shop & bargain', emoji: '🛍️', tag: 'milestone:shop'),
  Milestone(id: 'family', title: 'Talk about family', emoji: '👨‍👩‍👧', tag: 'milestone:family'),
  Milestone(id: 'chat', title: 'Have a basic chat', emoji: '💬', tag: 'milestone:chat'),
  Milestone(id: 'read', title: 'Read the script', emoji: '🔤', tag: 'milestone:read'),
];
