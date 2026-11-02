import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
  });

  tearDown(() => db.close());

  test('seed loads exercises', () async {
    final all = await db.exerciseDao.getAllExercises();
    expect(all.length, greaterThan(20));
  });

  test('filters by style', () async {
    final yoga = await db.exerciseDao.getByStyle('yoga');
    expect(yoga, isNotEmpty);
    expect(yoga.every((e) => e.style == 'yoga'), isTrue);
  });

  test('filters by equipment', () async {
    final bodyweight = await db.exerciseDao.getByEquipment('none');
    expect(bodyweight, isNotEmpty);
  });

  test('yoga exercises are hold-based', () async {
    final yoga = await db.exerciseDao.getByStyle('yoga');
    expect(yoga.every((e) => e.isHold), isTrue);
  });

  test('custom exercise can be created, updated, and deleted', () async {
    final id = await db.exerciseDao.insertExercise(ExercisesTableCompanion.insert(
      name: 'My Curl',
      muscleGroups: 'biceps',
      equipment: 'dumbbell',
      style: 'weightlifting',
      instructions: 'Curl it.',
      isPreset: const Value(false),
    ));

    final created = (await db.exerciseDao.getAllExercises())
        .firstWhere((e) => e.id == id);
    expect(created.isPreset, isFalse);

    await db.exerciseDao.updateExercise(created.copyWith(name: 'My Better Curl'));
    final updated =
        (await db.exerciseDao.getAllExercises()).firstWhere((e) => e.id == id);
    expect(updated.name, 'My Better Curl');

    await db.exerciseDao.deleteExercise(id);
    final remaining = await db.exerciseDao.getAllExercises();
    expect(remaining.any((e) => e.id == id), isFalse);
  });

  test('deleting an exercise still used by a routine throws', () async {
    final exerciseId = await db.exerciseDao.insertExercise(ExercisesTableCompanion.insert(
      name: 'Used Exercise',
      muscleGroups: 'legs',
      equipment: 'none',
      style: 'cardio',
      instructions: 'Do it.',
      isPreset: const Value(false),
    ));
    final routineId = await db.routineDao.createRoutine(
      name: 'Test Routine',
      description: '',
      style: 'cardio',
      goal: 'endurance',
      level: 'beginner',
      equipment: 'none',
      estimatedMinutes: 10,
    );
    await db.routineDao.addExerciseToRoutine(
      routineId: routineId,
      exerciseId: exerciseId,
      sortOrder: 0,
    );

    expect(() => db.exerciseDao.deleteExercise(exerciseId), throwsException);
  });

  test('two-handed dumbbell exercises require 2, single-arm ones require 1',
      () async {
    final all = await db.exerciseDao.getAllExercises();
    final press = all.firstWhere((e) => e.name == 'Dumbbell Bench Press');
    final row = all.firstWhere((e) => e.name == 'Dumbbell Row');
    expect(press.requiredQty, equals(2));
    expect(row.requiredQty, equals(1));
  });

  test('requiredQty defaults to 1 when not specified', () async {
    final id = await db.exerciseDao.insertExercise(ExercisesTableCompanion.insert(
      name: 'Test Move', muscleGroups: 'core', equipment: 'none', style: 'weightlifting',
      instructions: 'x',
    ));
    final all = await db.exerciseDao.getAllExercises();
    expect(all.firstWhere((e) => e.id == id).requiredQty, equals(1));
  });
}
