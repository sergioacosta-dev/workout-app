import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    await db.routineDao.createRoutine(
      name: 'Test Routine',
      description: '',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
  });

  tearDown(() => db.close());

  test('starts a session and retrieves it', () async {
    final routines = await db.routineDao.getAllRoutines();
    final sessionId = await db.sessionDao.startSession(routines.first.id);
    final session = await db.sessionDao.getSession(sessionId);
    expect(session, isNotNull);
    expect(session!.completedAt, isNull);
  });

  test('completes a session', () async {
    final routines = await db.routineDao.getAllRoutines();
    final sessionId = await db.sessionDao.startSession(routines.first.id);
    await db.sessionDao.completeSession(sessionId);
    final session = await db.sessionDao.getSession(sessionId);
    expect(session?.completedAt, isNotNull);
  });

  test('logs a set', () async {
    final routines = await db.routineDao.getAllRoutines();
    final exercises = await db.exerciseDao.getAllExercises();
    final sessionId = await db.sessionDao.startSession(routines.first.id);
    await db.sessionDao.logSet(
      sessionId: sessionId,
      exerciseId: exercises.first.id,
      setNumber: 1,
      reps: 10,
      weightKg: 20.0,
    );
    final sets = await db.sessionDao.getSetsForSession(sessionId);
    expect(sets.length, 1);
    expect(sets.first.reps, 10);
  });

  test('retrieves all completed sessions', () async {
    final routines = await db.routineDao.getAllRoutines();
    final id1 = await db.sessionDao.startSession(routines.first.id);
    await db.sessionDao.completeSession(id1);
    final id2 = await db.sessionDao.startSession(routines.first.id);
    await db.sessionDao.completeSession(id2);
    final sessions = await db.sessionDao.getCompletedSessions();
    expect(sessions.length, 2);
  });
}
