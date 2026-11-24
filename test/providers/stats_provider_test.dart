import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/stat_mapping.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/stats_provider.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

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
    container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)]);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  Future<void> logPushSession() async {
    final routine = (await db.routineDao.getAllRoutines()).first;
    final bench = (await db.select(db.exercisesTable).get())
        .firstWhere((e) => e.name == 'Dumbbell Bench Press');
    final id = await db.sessionDao.startSession(routine.id);
    for (var n = 1; n <= 3; n++) {
      await db.sessionDao.logSet(
          sessionId: id,
          exerciseId: bench.id,
          setNumber: n,
          reps: 10,
          weightKg: 20);
    }
    await db.sessionDao.completeSession(id);
  }

  test('empty db: no history, all stats 0, level 1', () async {
    final s = await container.read(statsProvider.future);
    expect(s.hasHistory, isFalse);
    expect(s.stats.values, everyElement(0));
    expect(s.level, 1);
    expect(s.sessionCount, 0);
  });

  test('completed push session raises push and sets hasHistory', () async {
    await logPushSession();
    final s = await container.read(statsProvider.future);
    expect(s.hasHistory, isTrue);
    expect(s.stats[StatKind.push]!, greaterThan(0));
    expect(s.sessionCount, 1);
  });

  test('deleting the routine and invalidating drops its history', () async {
    await logPushSession();
    expect((await container.read(statsProvider.future)).hasHistory, isTrue);
    final routine = (await db.routineDao.getAllRoutines()).first;
    await db.routineDao.deleteRoutine(routine.id);
    container.invalidate(statsProvider);
    final s = await container.read(statsProvider.future);
    expect(s.hasHistory, isFalse);
    expect(s.sessionCount, 0);
  });

  test('invalidate after completion refetches the new session', () async {
    expect((await container.read(statsProvider.future)).hasHistory, isFalse);
    await logPushSession();
    container.invalidate(statsProvider);
    final s = await container.read(statsProvider.future);
    expect(s.hasHistory, isTrue);
    expect(s.stats[StatKind.push]!, greaterThan(0));
  });

  test('no assessment leaves assessedLevel null', () async {
    final s = await container.read(statsProvider.future);
    expect(s.assessedLevel, isNull);
  });

  test('a settled assessment seeds the stats without regular history',
      () async {
    final routine = await db.routineDao.createRoutine(
      name: 'Starting level - Level 3',
      description: '',
      style: 'assessment',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 15,
      source: 'assessment',
    );
    final bench = (await db.select(db.exercisesTable).get())
        .firstWhere((e) => e.name == 'Push-Up');
    final sid = await db.sessionDao.startSession(routine);
    await db.sessionDao.logSet(
        sessionId: sid, exerciseId: bench.id, setNumber: 1, reps: 10);
    await db.sessionDao.completeSession(sid);
    await db.assessmentDao.insertAttempt(level: 3, rating: 3, settled: true);

    final s = await container.read(statsProvider.future);
    expect(s.assessedLevel, 3);
    expect(s.hasHistory, isFalse); // the assessment's own sets do not count
    for (final k in StatKind.values) {
      expect(s.stats[k], closeTo(35, 0.5), reason: '$k');
    }
  });

  test('a retake that settles lower replaces the earlier prior', () async {
    await db.assessmentDao.insertAttempt(level: 4, rating: 3, settled: true);
    await db.assessmentDao.insertAttempt(level: 2, rating: 3, settled: true);
    final s = await container.read(statsProvider.future);
    expect(s.assessedLevel, 2);
    for (final k in StatKind.values) {
      expect(s.stats[k], closeTo(22, 0.5), reason: '$k');
    }
  });
}
