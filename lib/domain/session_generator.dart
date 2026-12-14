import 'equipment_needs.dart';
import 'dart:math';

import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/equipment_eligibility.dart';
import 'package:workout_app/domain/movement_pattern.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/stat_mapping.dart';

/// One exercise slot in a generated session, with prescription values.
class GeneratedExercise {
  const GeneratedExercise({
    required this.exercise,
    required this.role,
    required this.sets,
    this.reps,
    this.durationSec,
    required this.restSec,
  });

  final ExercisesTableData exercise;
  final SessionRole role;
  final int sets;
  final int? reps;
  final int? durationSec;
  final int restSec;
}

/// Result of filling a formula: what fit, and one entry per slot that did not.
class SessionFill {
  const SessionFill({required this.exercises, required this.unfilled});

  final List<GeneratedExercise> exercises;
  final List<SessionRole> unfilled;
}

/// Which plan day a draft is for.
typedef PlanDayRef = ({int runId, int step, String name, int level});

/// A session draft the user can edit before starting.
class GenerateDraft {
  const GenerateDraft({
    required this.exercises,
    required this.formula,
    required this.level,
    required this.availableEquipment,
    this.placeId,
    this.type = WorkoutType.forYou,
    this.targets = const {},
    this.planDay,
    this.fixed = false,
  });

  final List<GeneratedExercise> exercises;
  final SessionFormula formula;
  final FitnessLevel level;
  final Map<String, int> availableEquipment;

  /// Kept so Regenerate and Swap stay within it.
  final WorkoutType type;
  final Set<MuscleTarget> targets;

  /// The place it was made for; saved with the workout.
  final int? placeId;

  /// Set when this is a day of a plan.
  final PlanDayRef? planDay;

  /// A written ritual: moves can be removed, never swapped or regenerated.
  final bool fixed;

  GenerateDraft copyWith({List<GeneratedExercise>? exercises}) => GenerateDraft(
    exercises: exercises ?? this.exercises,
    formula: formula,
    level: level,
    availableEquipment: availableEquipment,
    placeId: placeId,
    type: type,
    targets: targets,
    planDay: planDay,
    fixed: fixed,
  );
}

// Per-level values are indexed beginner / intermediate / advanced.
const _minReps = 5;
const _holdSeconds = [30, 45, 60];

class _Rx {
  const _Rx(this.sets, this.reps, this.duration, this.rest);
  final List<int> sets;
  final List<int>? reps;
  final List<int>? duration;
  final List<int> rest;
}

const _prescriptions = {
  SessionRole.strength: _Rx([2, 3, 4], [8, 10, 12], null, [60, 60, 45]),
  SessionRole.core: _Rx([2, 3, 3], [12, 15, 20], null, [45, 30, 30]),
  SessionRole.cardio: _Rx([2, 3, 4], null, [30, 40, 45], [30, 20, 15]),
  SessionRole.warmup: _Rx([1, 1, 1], null, [30, 40, 45], [10, 10, 10]),
  SessionRole.mobility: _Rx([1, 1, 1], null, [30, 45, 60], [15, 15, 15]),
};

/// Sets/reps/duration/rest for [e] in [role] at [level]. A hold exercise
/// never gets reps; it gets a hold duration instead. With [jitter], reps move
/// by -2, 0 or +2 (never below [_minReps]); nothing else varies.
GeneratedExercise prescribe(
  ExercisesTableData e,
  SessionRole role,
  FitnessLevel level, {
  Random? jitter,
}) {
  final i = level.index;
  final rx = _prescriptions[role]!;
  var reps = e.isHold ? null : rx.reps?[i];
  if (jitter != null && reps != null) {
    reps = max(_minReps, reps + (jitter.nextInt(3) - 1) * 2);
  }
  return GeneratedExercise(
    exercise: e,
    role: role,
    sets: rx.sets[i],
    reps: reps,
    durationSec: e.isHold ? _holdSeconds[i] : rx.duration?[i],
    restSec: rx.rest[i],
  );
}

// Max weakness bonus; must stay below the pattern weight (4) so slice-1
// variety does not collapse.
const _weaknessWeight = 1.5;

const _tiers = ['beginner', 'intermediate', 'advanced'];

/// Movement patterns a type limits strength moves to; null is no limit.
Set<MovementPattern>? _focusOf(WorkoutType type) => switch (type) {
  WorkoutType.upperBody => const {MovementPattern.push, MovementPattern.pull},
  WorkoutType.lowerBody => const {MovementPattern.legs},
  WorkoutType.push => const {MovementPattern.push},
  WorkoutType.pull => const {MovementPattern.pull},
  _ => null,
};

/// Whether a strength move belongs; picked [targets] override the type.
bool _inFocus(
  ExercisesTableData e,
  WorkoutType type,
  Set<MuscleTarget> targets,
) => targets.isEmpty
    ? _focusOf(type)?.contains(patternOf(e)) ?? true
    : targets.any((t) => t.muscles.contains(_primaryMuscle(e)));

/// The targets that have at least one move for this gear and level.
Set<MuscleTarget> availableTargets(
  List<ExercisesTableData> pool,
  Map<String, int> availableEquipment,
  FitnessLevel level,
) => {
  for (final t in MuscleTarget.values)
    if (_candidates(
      pool: pool,
      availableEquipment: availableEquipment,
      role: SessionRole.strength,
      level: level,
      type: WorkoutType.upperBody,
      targets: {t},
    ).isNotEmpty)
      t,
};

Iterable<ExercisesTableData> _candidates({
  required List<ExercisesTableData> pool,
  required Map<String, int> availableEquipment,
  required SessionRole role,
  required FitnessLevel level,
  required WorkoutType type,
  required Set<MuscleTarget> targets,
}) => pool.where(
  (e) =>
      e.role == role.name &&
      (role != SessionRole.strength || _inFocus(e, type, targets)) &&
      _tiers.indexOf(e.tier) <= level.index &&
      canDo(e, availableEquipment),
);

String _primaryMuscle(ExercisesTableData e) =>
    e.muscleGroups.split(',').first.trim();

double _weaknessBonus(ExercisesTableData e, Map<StatKind, double>? weakness) {
  if (weakness == null || weakness.isEmpty) return 0;
  var sum = 0.0;
  for (final w in statWeights(e).entries) {
    sum += w.value * (weakness[w.key] ?? 0);
  }
  return _weaknessWeight * sum;
}

/// Fills each block in order. Within a strength block it prefers an unused
/// movement pattern, then an unused muscle group, then equipment-specific
/// exercises, with random tie-breaking. Other roles use muscle then equipment.
/// [weakness] (per-stat 0..1, 1 = weakest) adds up to [_weaknessWeight] to the
/// score of exercises that train weak stats; null or empty adds nothing.
SessionFill fillFormula({
  required List<ExercisesTableData> pool,
  required SessionFormula formula,
  required Map<String, int> availableEquipment,
  required FitnessLevel level,
  Random? random,
  Map<StatKind, double>? weakness,
  WorkoutType type = WorkoutType.forYou,
  Set<MuscleTarget> targets = const {},
}) {
  final rng = random ?? Random();
  final chosenIds = <int>{};
  final exercises = <GeneratedExercise>[];
  final unfilled = <SessionRole>[];
  // A cardio machine may only take the first cardio slot, and then it stands
  // in for all of them.
  final cardioSlots = formula.blocks
      .where((b) => b.role == SessionRole.cardio)
      .fold(0, (sum, b) => sum + b.count);
  var machineAllowed = true;
  var machineChosen = false;

  for (final block in formula.blocks) {
    final usedMuscles = <String>{};
    final usedPatterns = <MovementPattern>{};
    final isStrength = block.role == SessionRole.strength;
    final isCardio = block.role == SessionRole.cardio;
    for (var slot = 0; slot < block.count; slot++) {
      if (isCardio && machineChosen) continue;
      final allowMachine = isCardio && machineAllowed;
      if (isCardio) machineAllowed = false;
      final candidates = _candidates(
        pool: pool,
        availableEquipment: availableEquipment,
        role: block.role,
        level: level,
        type: type,
        targets: targets,
      )
          .where(
            (e) =>
                !chosenIds.contains(e.id) &&
                (allowMachine || !isCardioMachine(e)),
          )
          .toList();
      if (candidates.isEmpty) {
        unfilled.add(block.role);
        continue;
      }
      // A fresh pattern (+4) usually dominates, but the other terms can sum to
      // 5, so the weakness bonus can outweigh it when a fresh-pattern candidate
      // reuses a muscle (no +2).
      double score(ExercisesTableData e) {
        final pattern = patternOf(e);
        final fresh =
            isStrength &&
            pattern != MovementPattern.other &&
            !usedPatterns.contains(pattern);
        return (fresh ? 4 : 0) +
            (usedMuscles.contains(_primaryMuscle(e)) ? 0 : 2) +
            (e.equipment == 'none' ? 0 : 1) +
            rng.nextDouble() * 0.5 +
            _weaknessBonus(e, weakness);
      }

      final scored = {for (final e in candidates) e: score(e)};
      final pick = candidates.reduce(
        (a, b) => scored[a]! >= scored[b]! ? a : b,
      );
      chosenIds.add(pick.id);
      usedMuscles.add(_primaryMuscle(pick));
      usedPatterns.add(patternOf(pick));
      if (isCardioMachine(pick)) {
        machineChosen = true;
        exercises.add(_steady(pick, kMachineSecondsPerSlot * cardioSlots));
      } else {
        exercises.add(prescribe(pick, block.role, level, jitter: rng));
      }
    }
  }
  return SessionFill(exercises: exercises, unfilled: unfilled);
}

/// One steady set of a cardio machine.
GeneratedExercise _steady(ExercisesTableData e, int seconds) =>
    GeneratedExercise(
      exercise: e,
      role: SessionRole.cardio,
      sets: 1,
      reps: null,
      durationSec: seconds,
      restSec: 15,
    );

/// One random eligible exercise for [role] not in [excludeExerciseIds], or null.
/// A cardio machine is offered only when [machineSeconds] is given (the one
/// being replaced was a machine), and keeps that length.
GeneratedExercise? pickReplacement({
  required List<ExercisesTableData> pool,
  required Set<int> excludeExerciseIds,
  required Map<String, int> availableEquipment,
  required SessionRole role,
  required FitnessLevel level,
  Random? random,
  int? machineSeconds,
  WorkoutType type = WorkoutType.forYou,
  Set<MuscleTarget> targets = const {},
}) {
  final candidates = _candidates(
    pool: pool,
    availableEquipment: availableEquipment,
    role: role,
    level: level,
    type: type,
    targets: targets,
  )
      .where(
        (e) =>
            !excludeExerciseIds.contains(e.id) &&
            (machineSeconds != null || !isCardioMachine(e)),
      )
      .toList();
  if (candidates.isEmpty) return null;
  final pick = candidates[(random ?? Random()).nextInt(candidates.length)];
  return isCardioMachine(pick)
      ? _steady(pick, machineSeconds!)
      : prescribe(pick, role, level);
}
