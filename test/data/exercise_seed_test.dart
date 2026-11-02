import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('seeding twice does not duplicate exercises', () async {
    await seedExercises(db);
    final first = (await db.exerciseDao.getAllExercises()).length;
    await seedExercises(db);
    expect((await db.exerciseDao.getAllExercises()).length, first);
  });

  test('seeding keeps existing ids and refreshes role/tier', () async {
    final id = await db.exerciseDao.insertExercise(
      ExercisesTableCompanion.insert(
        name: 'Plank',
        muscleGroups: 'core',
        equipment: 'none',
        style: 'weightlifting',
        instructions: 'old',
        isHold: const Value(true),
      ),
    );
    await seedExercises(db);
    final planks = (await db.exerciseDao.getAllExercises())
        .where((e) => e.name == 'Plank')
        .toList();
    expect(planks, hasLength(1));
    expect(planks.single.id, id);
    expect(planks.single.role, 'core');
  });

  test('new presets are added to a database that already has exercises', () async {
    await db.exerciseDao.insertExercise(
      ExercisesTableCompanion.insert(
        name: 'Old Custom',
        muscleGroups: 'core',
        equipment: 'none',
        style: 'weightlifting',
        instructions: 'x',
        isPreset: const Value(false),
      ),
    );
    await seedExercises(db);
    expect((await db.exerciseDao.getAllExercises()).length, greaterThan(20));
  });

  test('seeding refreshes requiredQty and isHold on existing presets', () async {
    final id = await db.exerciseDao.insertExercise(
      ExercisesTableCompanion.insert(
        name: 'Dumbbell Lateral Raise',
        muscleGroups: 'shoulders',
        equipment: 'dumbbells',
        style: 'weightlifting',
        instructions: 'old',
      ),
    );
    await seedExercises(db);
    final row = (await db.exerciseDao.getAllExercises()).firstWhere((e) => e.id == id);
    expect(row.requiredQty, 2);
    expect(row.instructions, isNot('old'));
  });
}
