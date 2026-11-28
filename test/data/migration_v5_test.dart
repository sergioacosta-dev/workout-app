import 'dart:io';

import 'package:drift/drift.dart'
    show MigrationStrategy, driftRuntimeOptions;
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

/// Dies right after the upgrade steps, before Drift finishes opening: what
/// happens if the app is closed at that moment.
class _ClosedAfterUpgrade extends AppDatabase {
  _ClosedAfterUpgrade(super.e) : super.forTesting();

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: super.migration.onUpgrade,
    beforeOpen: (_) async => throw StateError('closed'),
  );
}

/// A v4 database file with a profile that owns a yoga mat.
Future<File> _v4File() async {
  final dir = Directory.systemTemp.createTempSync('v4_interrupted');
  addTearDown(() => dir.deleteSync(recursive: true));
  final file = File('${dir.path}/app.db');
  final db = AppDatabase.forTesting(NativeDatabase(file));
  await db.userProfileDao.saveProfile(
    goal: 'Build muscle',
    why: 'x',
    level: 'Beginner',
    equipment: '{"Yoga Mat":1}',
    stylePref: 'mixed',
    timePref: '30 min',
  );
  await downgradeToV4(db);
  await db.close();
  return file;
}

Future<void> _expectUpgraded(AppDatabase db) async {
  final home = (await db.select(db.placesTable).get()).single;
  expect(OwnedEquipment.decode(home.equipment).counts, {'Yoga Mat': 1});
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

  test('a failed upgrade changes nothing and the next launch succeeds',
      () async {
    final file = await _v4File();
    // Hide the profile table so the last step fails, after the schema changes.
    var db = AppDatabase.forTesting(
      NativeDatabase(file, setup: (raw) {
        raw.execute('ALTER TABLE user_profile RENAME TO profile_hidden');
      }),
    );
    await expectLater(db.select(db.placesTable).get(), throwsA(anything));
    await db.close();

    db = AppDatabase.forTesting(
      NativeDatabase(file, setup: (raw) {
        raw.execute('ALTER TABLE profile_hidden RENAME TO user_profile');
      }),
    );
    addTearDown(db.close);
    await _expectUpgraded(db);
  });

  test('closing right after the upgrade steps still opens next time', () async {
    final file = await _v4File();
    var db = _ClosedAfterUpgrade(NativeDatabase(file));
    await expectLater(db.select(db.placesTable).get(), throwsA(anything));
    await db.close();

    final reopened = AppDatabase.forTesting(NativeDatabase(file));
    addTearDown(reopened.close);
    await _expectUpgraded(reopened);
  });
}
