import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';

import '../support/old_schema.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('v5 -> v6 keeps workouts and history, with no active plan', () async {
    final dir = Directory.systemTemp.createTempSync('v5_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/app.db');

    var db = AppDatabase.forTesting(NativeDatabase(file));
    final home = await db.placeDao.createPlace('Home');
    final routine = await db.routineDao.createRoutine(
      name: 'Old',
      description: '',
      style: 'mixed',
      goal: '',
      level: 'beginner',
      equipment: 'None',
      estimatedMinutes: 30,
      placeId: home,
    );
    final session = await db.sessionDao.startSession(routine);
    await db.sessionDao.completeSession(session);
    await downgradeToV5(db);
    await db.close();

    db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    final old = (await db.routineDao.getRoutineById(routine))!;
    expect((old.name, old.placeId, old.planRunId, old.planStep),
        ('Old', home, null, null));
    expect((await db.sessionDao.getCompletedSessions()).single.id, session);
    expect(await db.planDao.activeRun(), isNull);
    expect(await db.planDao.startRun('kickstart'), isPositive);
  });
}
