import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    final exercises = await db.exerciseDao.getAllExercises();
    final routineId = await db.routineDao.createRoutine(
      name: 'Seed Routine',
      description: '',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
    await db.routineDao.addExerciseToRoutine(
      routineId: routineId,
      exerciseId: exercises.first.id,
      sortOrder: 0,
    );
  });

  tearDown(() => db.close());

  test('creates and lists routines', () async {
    final routines = await db.routineDao.getAllRoutines();
    expect(routines.length, greaterThanOrEqualTo(1));
  });

  test('filters routines by goal', () async {
    final muscleRoutines = await db.routineDao.filterRoutines(goal: 'Build muscle');
    expect(muscleRoutines, isNotEmpty);
    expect(muscleRoutines.every((r) => r.goal == 'Build muscle'), isTrue);
  });

  test('gets exercises for a routine', () async {
    final routines = await db.routineDao.getAllRoutines();
    final exercises = await db.routineDao.getRoutineExercises(routines.first.id);
    expect(exercises, isNotEmpty);
  });

  test('creates custom routine', () async {
    final id = await db.routineDao.createRoutine(
      name: 'My Routine',
      description: 'Custom test routine',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'Dumbbells',
      estimatedMinutes: 30,
    );
    final routine = await db.routineDao.getRoutineById(id);
    expect(routine?.name, 'My Routine');
    expect(routine?.source, 'custom');
  });

  test('deletes custom routine', () async {
    final id = await db.routineDao.createRoutine(
      name: 'To Delete',
      description: '',
      style: 'cardio',
      goal: 'Lose weight',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 20,
    );
    await db.routineDao.deleteRoutine(id);
    final routine = await db.routineDao.getRoutineById(id);
    expect(routine, isNull);
  });

  test('deleting a done routine hides it and keeps its history', () async {
    final routineId = await db.routineDao.createRoutine(
      name: 'Has History',
      description: '',
      style: 'cardio',
      goal: 'Lose weight',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 20,
    );
    final exercises = await db.exerciseDao.getAllExercises();
    final sessionId = await db.sessionDao.startSession(routineId);
    await db.sessionDao.logSet(
      sessionId: sessionId,
      exerciseId: exercises.first.id,
      setNumber: 1,
      reps: 10,
    );
    await db.sessionDao.completeSession(sessionId);

    await db.routineDao.deleteRoutine(routineId);

    expect((await db.routineDao.getRoutineById(routineId))!.source, 'deleted');
    expect(await db.sessionDao.getSession(sessionId), isNotNull);
    expect(await db.sessionDao.getSetsForSession(sessionId), hasLength(1));
  });

  test('updates all editable routine fields', () async {
    final id = await db.routineDao.createRoutine(
      name: 'Original',
      description: 'Original desc',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
    await db.routineDao.updateRoutine(
      id: id,
      name: 'Renamed',
      description: 'New desc',
      style: 'cardio',
      goal: 'Lose weight',
      level: 'Advanced',
      equipment: 'Full gym',
      estimatedMinutes: 45,
    );
    final routine = await db.routineDao.getRoutineById(id);
    expect(routine?.name, 'Renamed');
    expect(routine?.description, 'New desc');
    expect(routine?.style, 'cardio');
    expect(routine?.goal, 'Lose weight');
    expect(routine?.level, 'Advanced');
    expect(routine?.equipment, 'Full gym');
    expect(routine?.estimatedMinutes, 45);
  });

  test('clearRoutineExercises removes only that routine\'s exercises', () async {
    final exercises = await db.exerciseDao.getAllExercises();
    final idA = await db.routineDao.createRoutine(
      name: 'A',
      description: '',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
    final idB = await db.routineDao.createRoutine(
      name: 'B',
      description: '',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
    await db.routineDao.addExerciseToRoutine(
      routineId: idA,
      exerciseId: exercises.first.id,
      sortOrder: 0,
    );
    await db.routineDao.addExerciseToRoutine(
      routineId: idB,
      exerciseId: exercises.first.id,
      sortOrder: 0,
    );

    await db.routineDao.clearRoutineExercises(idA);

    expect(await db.routineDao.getRoutineExercises(idA), isEmpty);
    expect(await db.routineDao.getRoutineExercises(idB), isNotEmpty);
  });

  test('duplicates a routine into an independent custom copy', () async {
    final presets = await db.routineDao.getAllRoutines();
    final source = presets.first;
    final sourceExercises = await db.routineDao.getRoutineExercises(source.id);

    final newId = await db.routineDao.duplicateRoutine(source.id);
    final copy = await db.routineDao.getRoutineById(newId);
    final copyExercises = await db.routineDao.getRoutineExercises(newId);

    expect(copy, isNotNull);
    expect(copy!.id, isNot(source.id));
    expect(copy.name, '${source.name} (Copy)');
    expect(copy.source, 'custom');
    expect(copy.style, source.style);
    expect(copy.goal, source.goal);
    expect(copy.level, source.level);
    expect(copy.equipment, source.equipment);
    expect(copy.estimatedMinutes, source.estimatedMinutes);

    expect(copyExercises.length, sourceExercises.length);
    for (var i = 0; i < sourceExercises.length; i++) {
      expect(copyExercises[i].exerciseId, sourceExercises[i].exerciseId);
      expect(copyExercises[i].sortOrder, sourceExercises[i].sortOrder);
      expect(copyExercises[i].sets, sourceExercises[i].sets);
      expect(copyExercises[i].reps, sourceExercises[i].reps);
      expect(copyExercises[i].durationSec, sourceExercises[i].durationSec);
      expect(copyExercises[i].restSec, sourceExercises[i].restSec);
    }

    // Mutating the source must not affect the copy (independent rows).
    await db.routineDao.deleteRoutine(source.id);
    expect(await db.routineDao.getRoutineById(newId), isNotNull);
  });

  Future<int> routineAt(int placeId) => db.routineDao.createRoutine(
    name: 'At a place',
    description: '',
    style: 'mixed',
    goal: '',
    level: 'beginner',
    equipment: '',
    estimatedMinutes: 10,
    placeId: placeId,
  );

  Future<int> insertPlace() => db.into(db.placesTable).insert(
    PlacesTableCompanion.insert(name: 'Gym', equipment: '{}'),
  );

  test('duplicating a routine keeps its place', () async {
    final place = await insertPlace();
    final copy = await db.routineDao.duplicateRoutine(await routineAt(place));
    expect((await db.routineDao.getRoutineById(copy))!.placeId, place);
  });

  test('deleting a place unlinks its routines without deleting them', () async {
    final place = await insertPlace();
    final id = await routineAt(place);
    await (db.delete(db.placesTable)..where((p) => p.id.equals(place))).go();
    expect((await db.routineDao.getRoutineById(id))!.placeId, isNull);
  });
}
