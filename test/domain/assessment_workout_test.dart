import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/assessment_ladder.dart';
import 'package:workout_app/domain/assessment_workout.dart';
import 'package:workout_app/domain/stat_mapping.dart';

const _order = [
  StatKind.push,
  StatKind.pull,
  StatKind.legs,
  StatKind.core,
  StatKind.stam,
  StatKind.flex,
];
const _tiers = ['beginner', 'intermediate', 'advanced'];
// Jumping or high-impact moves that must not appear in levels 1-2.
const _highImpact = {
  'Jumping Jack',
  'Burpee',
  'High Knees',
  'Jump Squat',
  'Tuck Jump',
  'Skater Hop',
  'Fast Feet',
  'Plank Jack',
  'Mountain Climber',
};

void main() {
  late AppDatabase db;
  late List<ExercisesTableData> pool;
  late Map<String, ExercisesTableData> byName;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    pool = await db.exerciseDao.getAllExercises();
    byName = {for (final e in pool) e.name: e};
  });
  tearDown(() => db.close());

  test('every level lists six existing, unique, bodyweight, single moves', () {
    expect(kAssessmentMoves.keys, [1, 2, 3, 4, 5]);
    for (final level in kAssessmentMoves.keys) {
      final names = kAssessmentMoves[level]!;
      expect(names, hasLength(6), reason: 'level $level');
      expect(names.toSet(), hasLength(6), reason: 'level $level');
      for (final n in names) {
        final e = byName[n];
        expect(e, isNotNull, reason: '$n missing from the library');
        expect(e!.equipment, 'none', reason: n);
        expect(e.requiredQty, 1, reason: n);
      }
    }
  });

  test('position i trains stat i (at least half the effort)', () {
    for (final level in kAssessmentMoves.keys) {
      for (var i = 0; i < 6; i++) {
        final n = kAssessmentMoves[level]![i];
        final w = statWeights(byName[n]!)[_order[i]] ?? 0;
        expect(w, greaterThanOrEqualTo(0.5),
            reason: '$n at level $level should train ${_order[i]}');
      }
    }
  });

  test('moves never get easier as the level rises', () {
    for (var i = 0; i < 6; i++) {
      var last = 0;
      for (var level = 1; level <= kAssessmentLevels; level++) {
        final tier = _tiers.indexOf(byName[kAssessmentMoves[level]![i]]!.tier);
        expect(tier, greaterThanOrEqualTo(last),
            reason: 'stat $i level $level');
        last = tier;
      }
    }
  });

  test('levels 1 and 2 contain no jumping or high-impact moves', () {
    for (final level in [1, 2]) {
      expect(
        kAssessmentMoves[level]!.where(_highImpact.contains),
        isEmpty,
        reason: 'level $level',
      );
    }
  });

  test('assessmentWorkout builds six comfortable, fixed prescriptions', () {
    for (var level = 1; level <= kAssessmentLevels; level++) {
      final w = assessmentWorkout(level, pool);
      expect(w.map((g) => g.exercise.name), kAssessmentMoves[level]);
      for (final g in w) {
        expect(g.sets, inInclusiveRange(1, 2), reason: g.exercise.name);
        final hasReps = g.reps != null;
        final hasDuration = g.durationSec != null;
        expect(hasReps != hasDuration, isTrue, reason: g.exercise.name);
        if (hasReps) expect(g.reps, inInclusiveRange(2, 12));
        if (hasDuration) expect(g.durationSec, inInclusiveRange(15, 45));
        if (g.exercise.isHold) expect(hasDuration, isTrue);
      }
      if (level == 1) expect(w.every((g) => g.sets == 1), isTrue);
    }
  });

  test('levels outside 1-5 throw', () {
    expect(() => assessmentWorkout(0, pool), throwsArgumentError);
    expect(() => assessmentWorkout(6, pool), throwsArgumentError);
  });

  test('a library missing an assessment move fails loudly', () {
    final broken = pool.where((e) => e.name != 'Crunch').toList();
    expect(() => assessmentWorkout(1, broken), throwsStateError);
  });
}
