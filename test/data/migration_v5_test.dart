import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/domain/weight_units.dart';

import '../support/old_schema.dart';

typedef _Upgraded = ({AppDatabase db, int? custom, int? assessment, int? session});

/// Builds a v4 install with [equipment] in the profile (null: no profile and
/// no workouts), then reopens it so the v4 -> v5 migration runs.
Future<_Upgraded> _upgrade(String? equipment) async {
  final dir = Directory.systemTemp.createTempSync('v4_migration');
  addTearDown(() => dir.deleteSync(recursive: true));
  final file = File('${dir.path}/app.db');

  var db = AppDatabase.forTesting(NativeDatabase(file));
  await seedExercises(db);
  int? custom, assessment, session;
  if (equipment != null) {
    await db.userProfileDao.saveProfile(
      goal: 'Build muscle',
      why: 'x',
      level: 'Beginner',
      equipment: equipment,
      stylePref: 'mixed',
      timePref: '30 min',
    );
    Future<int> routine(String source) => db.routineDao.createRoutine(
      name: 'Old $source',
      description: '',
      style: 'mixed',
      goal: '',
      level: 'beginner',
      equipment: 'None',
      estimatedMinutes: 30,
      source: source,
    );
    custom = await routine('custom');
    assessment = await routine('assessment');
    session = await db.sessionDao.startSession(custom);
    await db.sessionDao.logSet(
      sessionId: session,
      exerciseId: (await db.exerciseDao.getAllExercises()).first.id,
      setNumber: 1,
      reps: 9,
      weightKg: 12.5,
    );
    await db.sessionDao.completeSession(session);
  }
  await downgradeToV4(db);
  await db.close();

  db = AppDatabase.forTesting(NativeDatabase(file));
  addTearDown(db.close);
  return (db: db, custom: custom, assessment: assessment, session: session);
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  test('v4 -> v5 turns profile equipment into Home, keeping weights and unit',
      () async {
    final u = await _upgrade(
      '{"Dumbbells":{"10.0":2},"Yoga Mat":1,"_unit":"kg"}',
    );

    final home = (await u.db.select(u.db.placesTable).get()).single;
    expect(home.name, 'Home');
    final owned = OwnedEquipment.decode(home.equipment);
    expect(owned.dumbbellsKg, {10.0: 2});
    expect(owned.counts, {'Yoga Mat': 1});
    expect(owned.unit, WeightUnit.kg);

    expect((await u.db.routineDao.getRoutineById(u.custom!))!.placeId, home.id);
    expect(
      (await u.db.routineDao.getRoutineById(u.assessment!))!.placeId,
      isNull,
    );
    final sessions = await u.db.sessionDao.getCompletedSessions();
    expect(sessions.single.id, u.session);
    final set = (await u.db.sessionDao.getSetsForSession(u.session!)).single;
    expect((set.reps, set.weightKg), (9, 12.5));
  });

  for (final raw in ['', 'None', 'Dumbbells', '{broken']) {
    test('unreadable equipment "$raw" gives an empty Home', () async {
      final u = await _upgrade(raw);
      final home = (await u.db.select(u.db.placesTable).get()).single;
      expect(home.name, 'Home');
      expect(OwnedEquipment.decode(home.equipment).eligibilityCounts, isEmpty);
    });
  }

  test('a v4 install with no profile upgrades to one empty Home', () async {
    final u = await _upgrade(null);
    final home = (await u.db.select(u.db.placesTable).get()).single;
    expect(home.name, 'Home');
    expect(OwnedEquipment.decode(home.equipment).eligibilityCounts, isEmpty);
  });

  test('a fresh install has no places until onboarding', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    expect(await db.select(db.placesTable).get(), isEmpty);
  });
}
