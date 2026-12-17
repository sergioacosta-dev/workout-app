import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';

void main() {
  late AppDatabase db;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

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

  group('lastExerciseSets', lastExerciseSetsTests);
  group('assessment sessions', assessmentExclusionTests);
}

void assessmentExclusionTests() {
  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('completedSetsSince omits assessment sessions and keeps normal ones',
      () async {
    await seedExercises(db);
    final exercise = (await db.exerciseDao.getAllExercises()).first.id;
    Future<int> routine(String style) => db.routineDao.createRoutine(
          name: style,
          description: '',
          style: style,
          goal: 'Build muscle',
          level: 'Beginner',
          equipment: 'None',
          estimatedMinutes: 30,
          source: style == 'assessment' ? 'assessment' : 'custom',
        );
    Future<void> log(int routineId) async {
      final sid = await db.sessionDao.startSession(routineId);
      await db.sessionDao.logSet(
          sessionId: sid, exerciseId: exercise, setNumber: 1, reps: 5);
      await db.sessionDao.completeSession(sid);
    }

    await log(await routine('weightlifting'));
    await log(await routine('assessment'));
    final sets = await db.sessionDao
        .completedSetsSince(DateTime.now().subtract(const Duration(days: 1)));
    expect(sets, hasLength(1));
  });
}

void lastExerciseSetsTests() {
  late AppDatabase db;
  late int exerciseId;
  late int routineId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    exerciseId = (await db.exerciseDao.getAllExercises())
        .firstWhere((e) => e.name == 'Dumbbell Row')
        .id;
    routineId = await db.routineDao.createRoutine(
      name: 'R',
      description: '',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
    await db.routineDao.addExerciseToRoutine(
      routineId: routineId,
      exerciseId: exerciseId,
      sortOrder: 0,
      reps: 10,
    );
  });
  tearDown(() => db.close());

  Future<int> logSession(List<int> reps, {bool complete = true}) async {
    final sid = await db.sessionDao.startSession(routineId);
    for (var i = 0; i < reps.length; i++) {
      await db.sessionDao.logSet(
        sessionId: sid,
        exerciseId: exerciseId,
        setNumber: i + 1,
        reps: reps[i],
        weightKg: 4.54,
      );
    }
    if (complete) await db.sessionDao.completeSession(sid);
    return sid;
  }

  test('returns the newest completed session with its target reps', () async {
    await logSession([8, 8]);
    final newest = await logSession([12, 12, 11]);
    final current = await db.sessionDao.startSession(routineId);
    final r = await db.sessionDao.lastExerciseSets(
      exerciseId,
      excludeSessionId: current,
    );
    expect(r, isNotNull);
    expect(r!.sets.map((s) => s.reps), [12, 12, 11]);
    expect(r.sets.every((s) => s.sessionId == newest), isTrue);
    expect(r.targetReps, 10);
  });

  test('ignores incomplete sessions and the excluded session', () async {
    final done = await logSession([9]);
    final open = await logSession([12], complete: false);
    final r = await db.sessionDao.lastExerciseSets(
      exerciseId,
      excludeSessionId: open,
    );
    expect(r!.sets.single.sessionId, done);
    final none = await db.sessionDao.lastExerciseSets(
      exerciseId,
      excludeSessionId: done,
    );
    expect(none, isNull);
  });

  test('target reps are null when the routine has no row for the exercise',
      () async {
    final other = (await db.exerciseDao.getAllExercises())
        .firstWhere((e) => e.name == 'Goblet Squat')
        .id;
    final sid = await db.sessionDao.startSession(routineId);
    await db.sessionDao.logSet(
      sessionId: sid,
      exerciseId: other,
      setNumber: 1,
      reps: 10,
    );
    await db.sessionDao.completeSession(sid);
    final r = await db.sessionDao.lastExerciseSets(
      other,
      excludeSessionId: -1,
    );
    expect(r!.targetReps, isNull);
  });

  test('returns null when the exercise was never done', () async {
    expect(
      await db.sessionDao.lastExerciseSets(exerciseId, excludeSessionId: -1),
      isNull,
    );
  });

  test('assessment sets come only when asked for, with completion times',
      () async {
    final rid = await db.routineDao.createRoutine(
      name: 'Level check',
      description: '',
      style: 'assessment',
      goal: '',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 10,
    );
    final ex = (await db.exerciseDao.getAllExercises()).first;
    final sid = await db.sessionDao.startSession(rid);
    await db.sessionDao
        .logSet(sessionId: sid, exerciseId: ex.id, setNumber: 1, reps: 5);
    await db.sessionDao.completeSession(sid);
    await db.sessionDao.startSession(rid); // unfinished
    final since = DateTime(2000);
    expect(await db.sessionDao.completedSetsSince(since), isEmpty);
    expect(
        await db.sessionDao
            .completedSetsSince(since, includeAssessments: true),
        hasLength(1));
    expect(await db.sessionDao.completionTimes(), hasLength(1));
  });
}
