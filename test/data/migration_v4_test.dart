import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';

import '../support/old_schema.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('upgrading a v3 database keeps every existing row and adds assessments',
      () async {
    final dir = Directory.systemTemp.createTempSync('v3_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/app.db');

    // Build a database shaped like a v3 install: current tables minus
    // `assessments`, user_version 3, with real rows in the tables that matter.
    var db = AppDatabase.forTesting(NativeDatabase(file));
    await seedExercises(db);
    await db.userProfileDao.saveProfile(
      goal: 'Build muscle',
      why: 'x',
      level: 'Beginner',
      equipment: '{"Dumbbells":2}',
      stylePref: 'mixed',
      timePref: '30 min',
    );
    final routineId = await db.routineDao.createRoutine(
      name: 'Old routine',
      description: '',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
    final exerciseId = (await db.exerciseDao.getAllExercises()).first.id;
    final sessionId = await db.sessionDao.startSession(routineId);
    await db.sessionDao.logSet(
      sessionId: sessionId,
      exerciseId: exerciseId,
      setNumber: 1,
      reps: 9,
      weightKg: 12.5,
    );
    await db.sessionDao.completeSession(sessionId);
    final exerciseCount = (await db.exerciseDao.getAllExercises()).length;
    await downgradeToV4(db);
    await db.customStatement('DROP TABLE assessments');
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();

    // Reopen: Drift sees version 3 and must run the v3 -> v4 migration.
    db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);

    expect((await db.exerciseDao.getAllExercises()).length, exerciseCount);
    expect((await db.userProfileDao.getProfile())!.equipment, '{"Dumbbells":2}');
    final sessions = await db.sessionDao.getCompletedSessions();
    expect(sessions.single.id, sessionId);
    final sets = await db.sessionDao.getSetsForSession(sessionId);
    expect(sets.single.reps, 9);
    expect(sets.single.weightKg, 12.5);

    // The new table exists and works.
    expect(await db.assessmentDao.latestSettled(), isNull);
    await db.assessmentDao.insertAttempt(level: 2, rating: 3, settled: true);
    expect((await db.assessmentDao.latestSettled())!.level, 2);
  });
}
