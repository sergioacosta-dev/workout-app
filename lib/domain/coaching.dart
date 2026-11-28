/// One common form mistake. The self-check asks [question] (worded so "yes" is
/// good) and shows [fix] on "no".
class CoachingMistake {
  const CoachingMistake({
    required this.mistake,
    required this.question,
    required this.fix,
  });

  final String mistake;
  final String question;
  final String fix;
}

/// Written form coaching for one exercise.
class Coaching {
  const Coaching({
    required this.setup,
    required this.steps,
    required this.breathing,
    required this.cues,
    required this.mistakes,
    this.oneSided = false,
    this.startsWithLift = false,
    this.timerOnly = false,
    this.rep,
  });

  /// What counts as one rep; set on every move the app counts in reps.
  final String? rep;

  /// The rep definition as shown to the user, or null when there is none.
  String? get repLine => rep == null
      ? null
      : '1 rep = $rep${oneSided ? ' Do the target on each side, and log the reps for one side.' : ''}';

  final List<String> setup;
  final List<String> steps;
  final String breathing;

  /// Short reminders kept on screen during practice.
  final List<String> cues;
  final List<CoachingMistake> mistakes;

  /// Practiced one side at a time.
  final bool oneSided;

  /// The rep begins by lifting (rows, curls) instead of lowering.
  final bool startsWithLift;

  /// Lower/lift pacing makes no sense for this move; use the timer.
  final bool timerOnly;
}
