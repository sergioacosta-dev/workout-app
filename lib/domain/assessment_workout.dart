import '../data/database.dart';
import 'assessment_ladder.dart';
import 'session_formula.dart';
import 'session_generator.dart';

/// The six bodyweight moves of each assessment level, in stat order:
/// PUSH, PULL, LEGS, CORE, STAM, FLEX. Each stat climbs the same chains the
/// library already has (`tier` / `progressesTo`); levels 1-2 avoid jumping.
const Map<int, List<String>> kAssessmentMoves = {
  1: ['Wall Push-Up', 'Superman', 'Wall Sit', 'Crunch', 'Marching in Place', 'Chest Opener'],
  2: ['Knee Push-Up', 'Prone T Raise', 'Bodyweight Squat', 'Plank', 'Shadow Boxing', 'Seated Hamstring Stretch'],
  3: ['Push-Up', 'Reverse Snow Angel', 'Reverse Lunge', 'Plank Shoulder Tap', 'High Knees', 'Figure Four Stretch'],
  4: ['Diamond Push-Up', 'Superman Hold', 'Split Squat', 'Hollow Hold', 'Skater Hop', 'Deep Squat Hold'],
  5: ['Archer Push-Up', 'Prone Y-T-W Raise', 'Pistol Squat', 'Plank to Push-Up', 'Tuck Jump', 'Frog Stretch'],
};

// Fixed, comfortable prescriptions: never to failure, never more than 2 sets.
const _repsByLevel = {1: 6, 2: 8, 3: 10, 4: 10, 5: 8};
const _holdSecByLevel = {1: 20, 2: 25, 3: 30, 4: 35, 5: 40};
const _setsByLevel = {1: 1, 2: 1, 3: 2, 4: 2, 5: 2};
// Moves that are demanding per rep get fewer reps.
const _repOverride = {'Pistol Squat': 3, 'Archer Push-Up': 4, 'Plank to Push-Up': 5};
const _assessmentRestSec = 30;

/// The assessment workout for [level] (1-5) built from [pool]; throws
/// [ArgumentError] for an unknown level and [StateError] if the library lacks
/// one of the level's moves.
List<GeneratedExercise> assessmentWorkout(
  int level,
  List<ExercisesTableData> pool,
) {
  final names = kAssessmentMoves[level];
  if (names == null || level < 1 || level > kAssessmentLevels) {
    throw ArgumentError.value(level, 'level', 'must be 1-$kAssessmentLevels');
  }
  final byName = {for (final e in pool) e.name: e};
  return [
    for (final name in names)
      _prescribe(
        byName[name] ??
            (throw StateError('Assessment move "$name" is not in the library')),
        level,
      ),
  ];
}

GeneratedExercise _prescribe(ExercisesTableData e, int level) {
  final role = SessionRole.values.byName(e.role);
  final timed = e.isHold ||
      role == SessionRole.cardio ||
      role == SessionRole.mobility;
  return GeneratedExercise(
    exercise: e,
    role: role,
    sets: _setsByLevel[level]!,
    reps: timed ? null : (_repOverride[e.name] ?? _repsByLevel[level]!),
    durationSec: timed ? _holdSecByLevel[level]! : null,
    restSec: _assessmentRestSec,
  );
}
