import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/movement_pattern.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';
import 'package:workout_app/domain/stat_mapping.dart';

void main() {
  late AppDatabase db;
  late List<ExercisesTableData> pool;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    pool = await db.exerciseDao.getAllExercises();
  });
  tearDown(() => db.close());

  final weaknessCases = <String, Map<StatKind, double>?>{
    '': null,
    ' with a weakness map': {StatKind.pull: 1.0, StatKind.core: 0.6},
  };
  for (final goal in ['Build muscle', 'Stay active']) {
    for (final wc in weaknessCases.entries) {
    test('no-equipment beginner $goal sessions are balanced${wc.key}', () {
      for (var seed = 1; seed <= 20; seed++) {
        final formula = defaultFormula(goal: goal, time: '30 min');
        final strengthSlots = formula.blocks
            .where((b) => b.role == SessionRole.strength)
            .fold(0, (n, b) => n + b.count);
        final fill = fillFormula(
          pool: pool,
          formula: formula,
          availableEquipment: const {},
          level: FitnessLevel.beginner,
          random: Random(seed),
          weakness: wc.value,
        );
        final patterns = {
          for (final g in fill.exercises)
            if (g.role == SessionRole.strength) patternOf(g.exercise),
        };
        expect(fill.unfilled, isEmpty, reason: 'seed $seed');
        expect(strengthSlots, goal == 'Build muscle' ? 3 : 2);
        if (strengthSlots >= 3) {
          expect(
            patterns,
            contains(MovementPattern.pull),
            reason: 'seed $seed',
          );
          expect(
            patterns,
            contains(MovementPattern.legs),
            reason: 'seed $seed',
          );
        } else {
          // With two strength slots (Stay active) we cannot guarantee both pull and legs.
          expect(
            patterns.length,
            greaterThanOrEqualTo(2),
            reason: 'seed $seed',
          );
        }
      }
    });
  }  }
}
