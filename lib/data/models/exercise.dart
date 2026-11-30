import 'flashcard.dart';

/// Kinds of practice a card can be shown as.
enum ExerciseType {
  /// Read the front, recall the meaning. Never needs audio.
  flashcard,

  /// Pick the meaning from options. Audio optional.
  multipleChoice,

  /// Hear it, type/pick it. Cannot work without audio.
  listening,

  /// Trace a script letter. No audio.
  tracing;

  /// How much this exercise *format* depends on audio (independent of the card).
  AudioMode get audioMode => this == listening ? AudioMode.needs : AudioMode.ignores;

  /// Reading/recall formats: always usable silently.
  bool get isSilent => audioMode != AudioMode.needs;

  /// Parses a pack's `silentVariant` value. Accepts the enum names plus the
  /// friendlier `reading` / `recall` / `mcq` / `trace` aliases. Returns null for
  /// unknown values or any audio-dependent format (a silent variant must be silent).
  static ExerciseType? parseSilent(String? value) {
    final type = switch (value) {
      'flashcard' || 'reading' || 'recall' => ExerciseType.flashcard,
      'multipleChoice' || 'mcq' || 'choice' => ExerciseType.multipleChoice,
      'tracing' || 'trace' => ExerciseType.tracing,
      _ => null,
    };
    return type;
  }
}
