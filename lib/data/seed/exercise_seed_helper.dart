import 'package:drift/drift.dart';
import '../database.dart';

/// Builds a preset exercise row. [role] is one of warmup|cardio|strength|core|
/// mobility; [tier] one of beginner|intermediate|advanced; [progressesTo] is
/// the name of the harder variant this exercise leads to.
ExercisesTableCompanion presetExercise(
  String name,
  String muscleGroups,
  String equipment,
  String style,
  String instructions, {
  required String role,
  String tier = 'beginner',
  String? progressesTo,
  bool isHold = false,
  int requiredQty = 1,
}) => ExercisesTableCompanion.insert(
  name: name,
  muscleGroups: muscleGroups,
  equipment: equipment,
  style: style,
  instructions: instructions,
  role: Value(role),
  tier: Value(tier),
  progressesTo: Value(progressesTo),
  isHold: Value(isHold),
  requiredQty: Value(requiredQty),
);
