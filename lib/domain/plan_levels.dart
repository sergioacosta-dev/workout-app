/// "New Game+": each counted run of a plan makes the next one harder. Pure Dart.
library;

import 'plans.dart';
import 'session_generator.dart';

const kMaxPlanLevel = 5;

/// Sessions get longer from this level.
const _longerFrom = 4;
const _times = ['15 min', '30 min', '45 min', '60 min+'];

/// Reps or seconds at [level]: 10% more per level, rounded up.
int scaleForLevel(int value, int level) => (value * (9 + level) + 9) ~/ 10;

String timeAtLevel(String time, int level) {
  final i = _times.indexOf(time);
  if (level < _longerFrom || i < 0 || i == _times.length - 1) return time;
  return _times[i + 1];
}

/// A ritual's moves at [level]. "Longer" means one more set of every multi-set
/// move; two-sided moves stay at one set per side.
List<PlanMove> movesAtLevel(List<PlanMove> moves, int level) => [
  for (final m in moves)
    PlanMove(
      m.name,
      m.role,
      sets: level >= _longerFrom && m.sets > 1 && !m.perSide
          ? m.sets + 1
          : m.sets,
      reps: m.reps == null ? null : scaleForLevel(m.reps!, level),
      seconds: m.seconds == null ? null : scaleForLevel(m.seconds!, level),
      restSec: m.restSec,
      perSide: m.perSide,
    ),
];

/// A generated exercise at [level]: more reps or a longer hold, same sets.
GeneratedExercise exerciseAtLevel(GeneratedExercise g, int level) =>
    GeneratedExercise(
      exercise: g.exercise,
      role: g.role,
      sets: g.sets,
      reps: g.reps == null ? null : scaleForLevel(g.reps!, level),
      durationSec: g.durationSec == null
          ? null
          : scaleForLevel(g.durationSec!, level),
      restSec: g.restSec,
    );

/// [PlanStep.label] as it reads at [level].
String stepLabel(PlanStep step, int level) {
  if (step.isRest) return step.label;
  if (step.type case final type?) {
    final finale = step.isFinal ? 'Final · ' : '';
    return '$finale${type.label} · ${timeAtLevel(step.time!, level)}';
  }
  // ponytail: the extra set is taken as a flat 10 minutes, not computed.
  final minutes = int.parse(step.time!.split(' ').first);
  return 'Ritual · ${level >= _longerFrom ? minutes + 10 : minutes} min';
}

/// Whether a run earns the next level: a finished workout for every step in
/// [workoutSteps] and 80% of their planned sets. [sets] maps a step to
/// (planned, logged).
bool runCounted({
  required Set<int> workoutSteps,
  required Map<int, (int, int)> sets,
}) {
  var planned = 0;
  var logged = 0;
  for (final step in workoutSteps) {
    final s = sets[step];
    if (s == null) return false;
    planned += s.$1;
    logged += s.$2 < s.$1 ? s.$2 : s.$1;
  }
  return planned > 0 && logged * 5 >= planned * 4;
}
