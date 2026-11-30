import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/repositories/pack_repository.dart';
import '../../data/repositories/settings_store.dart';

/// Answers collected across the onboarding steps. Nothing is saved until
/// [OnboardingNotifier.finish], so backing out never leaves half a profile.
@immutable
class OnboardingDraft {
  const OnboardingDraft({
    this.name = '',
    this.packId = 'ml-core',
    this.reason = 'travel',
    this.interests = const {'food'},
    this.goal = DailyGoal.regular,
  });

  final String name;
  final String packId;
  final String? reason;
  final Set<String> interests;
  final DailyGoal goal;

  OnboardingDraft copyWith({String? name, String? packId, String? reason, Set<String>? interests, DailyGoal? goal}) =>
      OnboardingDraft(
        name: name ?? this.name,
        packId: packId ?? this.packId,
        reason: reason ?? this.reason,
        interests: interests ?? this.interests,
        goal: goal ?? this.goal,
      );
}

/// Why people learn — shown on the "Why + interests" step.
const onboardingReasons = <String, (String emoji, String label)>{
  'travel': ('✈️', 'Travel Kerala'),
  'family': ('❤️', 'Family & love'),
  'work': ('💼', 'Work'),
  'culture': ('🎬', 'Movies & culture'),
  'faith': ('🙏', 'Faith & community'),
  'fun': ('🧠', 'Just for fun'),
};

/// Interest chips (tune which topics surface first).
const onboardingInterests = <String, (String emoji, String label)>{
  'food': ('🍲', 'Food'),
  'travel': ('🛺', 'Getting around'),
  'family': ('👨‍👩‍👧', 'Family'),
  'shopping': ('🛍️', 'Shopping'),
  'movies': ('🎬', 'Movies'),
  'music': ('🎵', 'Music'),
};

class OnboardingNotifier extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() {
    final s = ref.read(settingsProvider);
    return OnboardingDraft(
      name: s.name == 'Learner' ? '' : s.name,
      packId: s.packId,
      reason: s.reason ?? 'travel',
      interests: s.interests.isEmpty ? const {'food'} : s.interests,
      goal: s.goal,
    );
  }

  void setName(String name) => state = state.copyWith(name: name);

  /// Only packs that are on the device can be chosen now; the rest download
  /// later from the store. Returns false (and keeps the current choice) for
  /// a pack that is not available yet.
  bool choosePack(PackListing listing) {
    if (!listing.isBundled) return false;
    state = state.copyWith(packId: listing.id);
    return true;
  }

  void setReason(String reason) => state = state.copyWith(reason: reason);

  void toggleInterest(String id) {
    final next = {...state.interests};
    if (!next.remove(id)) next.add(id);
    state = state.copyWith(interests: next);
  }

  void setGoal(DailyGoal goal) => state = state.copyWith(goal: goal);

  /// Saves the answers and marks onboarding done.
  Future<void> finish() {
    final d = state;
    return ref
        .read(settingsProvider.notifier)
        .update(
          (s) => s.copyWith(
            onboarded: true,
            packId: d.packId,
            reason: d.reason,
            interests: d.interests,
            goal: d.goal,
            name: d.name.trim().isEmpty ? s.name : d.name.trim(),
          ),
        );
  }
}

final onboardingProvider = NotifierProvider<OnboardingNotifier, OnboardingDraft>(OnboardingNotifier.new);
