import '../data/database.dart';

enum MovementPattern { push, pull, legs, other }

const _tokenPattern = {
  'chest': MovementPattern.push,
  'shoulders': MovementPattern.push,
  'triceps': MovementPattern.push,
  'back': MovementPattern.pull,
  'biceps': MovementPattern.pull,
  'lats': MovementPattern.pull,
  'forearms': MovementPattern.pull,
  'quads': MovementPattern.legs,
  'glutes': MovementPattern.legs,
  'hamstrings': MovementPattern.legs,
  'calves': MovementPattern.legs,
  'adductors': MovementPattern.legs,
};

/// Pattern of an exercise, derived from its first (primary) muscle token.
MovementPattern patternOf(ExercisesTableData e) =>
    _tokenPattern[e.muscleGroups.split(',').first.trim().toLowerCase()] ??
    MovementPattern.other;
