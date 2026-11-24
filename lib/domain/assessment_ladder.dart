/// The "Find your starting level" ladder: five bodyweight levels, rated after
/// each workout; too easy climbs, too hard descends, and the ladder never
/// revisits a level, so it always stops within five attempts.
const int kAssessmentLevels = 5;

/// Starting value for every stat at a settled level.
const Map<int, double> kStartingStat = {
  1: 10,
  2: 22,
  3: 35,
  4: 48,
  5: 60,
};

class AssessmentAttempt {
  const AssessmentAttempt(this.level, this.rating);
  final int level;
  final int rating; // 1 "too easy" ... 5 "barely finished"
}

/// Exactly one of the two is non-null.
class LadderStep {
  const LadderStep({this.nextLevel, this.settledLevel});
  final int? nextLevel;
  final int? settledLevel;
}

/// What happens after the latest attempt in [run] (oldest first). Settles at
/// the highest level the user rated 3 or easier.
LadderStep nextStep(List<AssessmentAttempt> run) {
  if (run.isEmpty) throw ArgumentError('run must not be empty');
  for (final a in run) {
    if (a.rating < 1 || a.rating > 5) {
      throw ArgumentError.value(a.rating, 'rating', 'must be 1-5');
    }
    if (a.level < 1 || a.level > kAssessmentLevels) {
      throw ArgumentError.value(a.level, 'level', 'must be 1-$kAssessmentLevels');
    }
  }
  final last = run.last;
  final tried = {for (final a in run) a.level};
  if (last.rating == 3) return LadderStep(settledLevel: last.level);

  if (last.rating <= 2) {
    final up = last.level + 1;
    if (up > kAssessmentLevels || tried.contains(up)) {
      return LadderStep(settledLevel: last.level);
    }
    return LadderStep(nextLevel: up);
  }

  final down = last.level - 1;
  if (down < 1) return LadderStep(settledLevel: last.level);
  // The lower level was already tried and rated easy: that is the fit.
  if (tried.contains(down)) return LadderStep(settledLevel: down);
  return LadderStep(nextLevel: down);
}

/// The level the Home card offers: [startLevel] for a fresh run, the next
/// level mid-run, null once the run has settled.
int? levelToOffer(List<AssessmentAttempt> run, {int startLevel = 1}) =>
    run.isEmpty ? startLevel : nextStep(run).nextLevel;
