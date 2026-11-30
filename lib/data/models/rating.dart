/// Learner's answer. The 2-button UI maps "Again" → [again], "Got it" → [good].
enum Rating {
  again(1),
  hard(2),
  good(3),
  easy(4);

  const Rating(this.grade);
  final int grade;

  /// The two-button review UI: "Again" / "Got it".
  static Rating fromGotIt(bool gotIt) => gotIt ? Rating.good : Rating.again;
}
