import 'package:drift/drift.dart';
import '../database.dart';
import 'exercises/cardio_exercises.dart';
import 'exercises/core_exercises.dart';
import 'exercises/mobility_exercises.dart';
import 'exercises/strength_exercises.dart';
import 'exercises/warmup_exercises.dart';

/// Idempotent: inserts presets missing by name and refreshes every preset
/// field on existing ones. Updates in place so routine rows that
/// reference exercise ids stay valid. Runs on every launch, so adding a new
/// preset only means appending it to one of the lists under `exercises/`.
Future<void> seedExercises(AppDatabase db) async {
  final presets = [
    ...warmupExercises,
    ...cardioExercises,
    ...strengthExercises,
    ...coreExercises,
    ...mobilityExercises,
  ];
  final existing = {
    for (final e in await db.exerciseDao.getAllExercises()) e.name: e,
  };
  for (final p in presets) {
    final current = existing[p.name.value];
    if (current == null) {
      await db.exerciseDao.insertExercise(p);
    } else if (current.isPreset) {
      // Update in place (never delete/reinsert) so routine FKs stay valid.
      final next = current.copyWith(
        muscleGroups: p.muscleGroups.value,
        equipment: p.equipment.value,
        style: p.style.value,
        instructions: p.instructions.value,
        isHold: p.isHold.value,
        requiredQty: p.requiredQty.value,
        role: p.role.value,
        tier: p.tier.value,
        progressesTo: Value(p.progressesTo.value),
      );
      if (next != current) await db.exerciseDao.updateExercise(next);
    }
  }
}
