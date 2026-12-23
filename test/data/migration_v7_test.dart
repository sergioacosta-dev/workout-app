import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/plan_lives.dart';

import '../support/old_schema.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('v6 -> v7 keeps the active run, as casual', () async {
    final dir = Directory.systemTemp.createTempSync('v6_migration');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/app.db');

    var db = AppDatabase.forTesting(NativeDatabase(file));
    final run = await db.planDao.startRun('kickstart');
    await downgradeToV6(db);
    await db.close();

    db = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(db.close);
    final kept = (await db.planDao.activeRun())!;
    expect((kept.id, kept.planKey, kept.mode), (run, 'kickstart', 'casual'));
    final next = await db.planDao.startRun(
      'kickstart',
      mode: PlanMode.hardcore,
    );
    expect((await db.planDao.activeRun())!.id, next);
  });
}
