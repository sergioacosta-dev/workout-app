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

  group('session queries', () {
    Future<int> routineId() async =>
        (await db.routineDao.getAllRoutines()).first.id;

    Future<int> finished(int exId,
        {required List<int> reps, double? weight, int? hold}) async {
      final dao = db.sessionDao;
      final id = await dao.startSession(await routineId());
      for (var i = 0; i < reps.length; i++) {
        await dao.logSet(
            sessionId: id,
            exerciseId: exId,
            setNumber: i + 1,
            reps: reps[i],
            weightKg: weight,
            holdSec: hold);
      }
      await dao.completeSession(id);
      return id;
    }

    test("lastPerformance returns the latest finished session's sets and last set values",
        () async {
      final ex = (await db.exerciseDao.getAllExercises()).first.id;
      await finished(ex, reps: [5, 5], weight: 10);
      final newer = await finished(ex, reps: [8, 7, 6], weight: 20, hold: 30);
      final other = await db.sessionDao.startSession(await routineId());
      final perf =
          await db.sessionDao.lastPerformance(ex, excludeSessionId: other);
      expect(newer, isNot(other));
      expect(perf, isNotNull);
      expect(perf!.sets, 3);
      expect(perf.reps, 6);
      expect(perf.weightKg, 20);
      expect(perf.holdSec, 30);
    });

    test('lastPerformance ignores the excluded and unfinished sessions',
        () async {
      final ex = (await db.exerciseDao.getAllExercises()).first.id;
      final older = await finished(ex, reps: [5], weight: 10);
      final excluded = await finished(ex, reps: [9], weight: 30);
      final dao = db.sessionDao;
      final open = await dao.startSession(await routineId());
      await dao.logSet(
          sessionId: open, exerciseId: ex, setNumber: 1, reps: 99);
      final perf = await dao.lastPerformance(ex, excludeSessionId: excluded);
      expect(older, isNot(excluded));
      expect(perf!.reps, 5);
      expect(perf.sets, 1);
    });

    test('lastPerformance is null for an exercise never done', () async {
      final ex = (await db.exerciseDao.getAllExercises()).first.id;
      expect(await db.sessionDao.lastPerformance(ex, excludeSessionId: -1),
          isNull);
    });

    test('finishEarly completes a session that has a set', () async {
      final ex = (await db.exerciseDao.getAllExercises()).first.id;
      final dao = db.sessionDao;
      final id = await dao.startSession(await routineId());
      await dao.logSet(sessionId: id, exerciseId: ex, setNumber: 1, reps: 5);
      await dao.finishEarly(id);
      expect((await dao.getSession(id))?.completedAt, isNotNull);
    });

    test('finishEarly deletes a session with no sets', () async {
      final dao = db.sessionDao;
      final id = await dao.startSession(await routineId());
      await dao.finishEarly(id);
      expect(await dao.getSession(id), isNull);
    });

    test('trainedDaysSince returns one local date per day even with two sessions that day',
        () async {
      final dao = db.sessionDao;
      final rid = await routineId();
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, now.day);
      for (final h in [1, 2]) {
        final id = await dao.startSession(rid);
        await (db.update(db.workoutSessionsTable)
              ..where((s) => s.id.equals(id)))
            .write(WorkoutSessionsTableCompanion(
                startedAt: Value(day.add(Duration(hours: h)))));
        await dao.completeSession(id);
      }
      final days =
          await dao.trainedDaysSince(day.subtract(const Duration(days: 1)));
      expect(days, {day});
    });

    test('completedCountSince counts only completed sessions', () async {
      final dao = db.sessionDao;
      final rid = await routineId();
      final a = await dao.startSession(rid);
      await dao.completeSession(a);
      await dao.startSession(rid);
      final since = DateTime.now().subtract(const Duration(days: 1));
      expect(await dao.completedCountSince(since), 1);
    });

    test('lastCompletedSession returns null when none', () async {
      expect(await db.sessionDao.lastCompletedSession(), isNull);
    });
  });

  group('completedSetsSince', () {
    final since = DateTime(2026, 1, 1);

    Future<int> session({DateTime? completedAt}) async {
      final r = (await db.routineDao.getAllRoutines()).first;
      final id = await db.sessionDao.startSession(r.id);
      if (completedAt != null) {
        await (db.update(db.workoutSessionsTable)
              ..where((s) => s.id.equals(id)))
            .write(WorkoutSessionsTableCompanion(completedAt: Value(completedAt)));
      }
      return id;
    }

    Future<int> exId() async => (await db.select(db.exercisesTable).get()).first.id;

    test('returns completed sets stamped with the session completedAt', () async {
      final at = DateTime(2026, 3, 5, 10);
      final id = await session(completedAt: at);
      await db.sessionDao.logSet(
          sessionId: id, exerciseId: await exId(), setNumber: 1, reps: 8, weightKg: 20);
      final sets = await db.sessionDao.completedSetsSince(since);
      expect(sets, hasLength(1));
      expect(sets.single.at, at);
      expect(sets.single.reps, 8);
      expect(sets.single.weightKg, 20);
      expect(sets.single.exercise.id, await exId());
    });

    test('ignores a session with null completedAt', () async {
      final id = await session();
      await db.sessionDao.logSet(
          sessionId: id, exerciseId: await exId(), setNumber: 1, reps: 8);
      expect(await db.sessionDao.completedSetsSince(since), isEmpty);
    });

    test('ignores an early-finished empty (deleted) session', () async {
      final id = await session();
      await db.sessionDao.finishEarly(id);
      expect(await db.sessionDao.completedSetsSince(since), isEmpty);
    });

    test('excludes sets older than since', () async {
      final id = await session(completedAt: DateTime(2025, 12, 31));
      await db.sessionDao.logSet(
          sessionId: id, exerciseId: await exId(), setNumber: 1, reps: 8);
      expect(await db.sessionDao.completedSetsSince(since), isEmpty);
    });

    test('excludes sets with completed == false', () async {
      final id = await session(completedAt: DateTime(2026, 3, 5));
      await db.into(db.sessionSetsTable).insert(SessionSetsTableCompanion.insert(
          sessionId: id,
          exerciseId: await exId(),
          setNumber: 1,
          reps: const Value(8),
          completed: const Value(false)));
      expect(await db.sessionDao.completedSetsSince(since), isEmpty);
    });
  });
}
