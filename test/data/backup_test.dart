import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/backup.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/plan_lives.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  late AppDatabase db;
  late AppDatabase other;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    other = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    await seedExercises(other);
  });
  tearDown(() async {
    await db.close();
    await other.close();
  });

  /// One finished workout with a weighted set and a user-made exercise.
  Future<void> fill(AppDatabase d, {double weight = 40}) async {
    await d.userProfileDao.saveProfile(
      goal: 'Stay active', why: 'General health', level: 'Beginner',
      equipment: '{}', stylePref: 'Mixed', timePref: '30 min',
    );
    final ex = await d.exerciseDao.insertExercise(
      ExercisesTableCompanion.insert(
        name: 'My Carry', muscleGroups: 'core', equipment: 'None',
        style: 'weightlifting', instructions: 'walk',
        isPreset: const Value(false),
      ),
    );
    final routine = await d.routineDao.createRoutine(
      name: 'r', description: '', style: 'weightlifting', goal: '',
      level: 'Beginner', equipment: 'None', estimatedMinutes: 30,
    );
    final sid = await d.sessionDao.startSession(routine);
    await d.sessionDao.logSet(
      sessionId: sid, exerciseId: ex, setNumber: 1, reps: 8, weightKg: weight,
    );
    await d.sessionDao.completeSession(sid);
  }

  Future<Map<String, List<Map<String, Object?>>>> dump(AppDatabase d) async => {
    for (final t in d.allTables)
      t.actualTableName: [
        for (final r in await d
            .customSelect('SELECT * FROM ${t.actualTableName} ORDER BY id')
            .get())
          r.data,
      ],
  };

  Future<String> backupOf(AppDatabase d) => exportBackup(d, theme: 'blush');

  test('every table goes into the file', () async {
    final json = jsonDecode(await backupOf(db)) as Map<String, dynamic>;
    expect(
      (json['tables'] as Map).keys.toSet(),
      db.allTables.map((t) => t.actualTableName).toSet(),
    );
  });

  test('restore replaces the device with exactly what was backed up', () async {
    await fill(db);
    await fill(other, weight: 10);
    final backup = parseBackup(db, await backupOf(db));

    await restoreBackup(other, backup);

    expect(await dump(other), await dump(db));
    expect(backup.theme, 'blush');
    expect(backup.finishedWorkouts, 1);
  });

  test('a restored device takes new workouts without id clashes', () async {
    await fill(db);
    await restoreBackup(other, parseBackup(db, await backupOf(db)));
    await fill(other);
    expect((await dump(other))['workout_sessions']!.length, 2);
  });

  test('a weight that is not a number is backed up as no weight', () async {
    await fill(db, weight: double.infinity);
    final backup = parseBackup(db, await backupOf(db));
    await restoreBackup(other, backup);
    expect((await dump(other))['session_sets']!.single['weight_kg'], isNull);
  });

  group('an older backup', () {
    late Map<String, dynamic> good;

    setUp(() async {
      await fill(db);
      await fill(other, weight: 10);
      good = jsonDecode(await backupOf(db)) as Map<String, dynamic>;
      good['schema'] = db.schemaVersion - 1;
    });

    List rows(String table) => (good['tables'] as Map)[table] as List;

    Future<void> restore(Map<String, dynamic> file) =>
        restoreBackup(other, parseBackup(other, jsonEncode(file)));

    test('gets the default for a column it predates', () async {
      for (final r in rows('exercises')) {
        (r as Map).remove('tier');
      }
      await restore(good);
      final mine = (await dump(other))['exercises']!.firstWhere(
        (r) => r['name'] == 'My Carry',
      );
      expect(mine['tier'], 'beginner');
    });

    test('a v6 backup without the plan mode restores as casual', () async {
      await db.planDao.startRun('kickstart', mode: PlanMode.hardcore);
      final v6 = jsonDecode(await backupOf(db)) as Map<String, dynamic>;
      v6['schema'] = 6;
      final runs = (v6['tables'] as Map)['plan_runs'] as List;
      expect(runs, isNotEmpty);
      for (final r in runs) {
        (r as Map).remove('mode');
      }
      await restore(v6);
      expect((await other.planDao.activeRun())!.mode, 'casual');
    });

    test('may lack a whole table that did not exist yet', () async {
      (good['tables'] as Map).remove('plan_runs');
      await restore(good);
      expect((await dump(other))['plan_runs'], isEmpty);
      expect((await dump(other))['session_sets'], isNotEmpty);
    });

    test('is still refused when a required value cannot be filled', () async {
      for (final r in rows('workout_sessions')) {
        (r as Map).remove('started_at');
      }
      expect(
        () => parseBackup(other, jsonEncode(good)),
        throwsA(isA<BackupException>()),
      );
    });

    test('is still refused with a table this app does not know', () {
      (good['tables'] as Map)['mystery'] = [];
      expect(
        () => parseBackup(other, jsonEncode(good)),
        throwsA(isA<BackupException>()),
      );
    });

    test('is refused for a nonsense schema number', () {
      for (final bad in [0, -1, 'five', null]) {
        good['schema'] = bad;
        expect(
          () => parseBackup(other, jsonEncode(good)),
          throwsA(isA<BackupException>()),
          reason: '$bad',
        );
      }
    });
  });

  group('a bad file changes nothing', () {
    late Map<String, dynamic> good;

    setUp(() async {
      await fill(db);
      await fill(other, weight: 10);
      good = jsonDecode(await backupOf(db)) as Map<String, dynamic>;
    });

    Future<void> refused(String source) async {
      final before = await dump(other);
      await expectLater(
        () async => restoreBackup(other, parseBackup(other, source)),
        throwsA(isA<BackupException>()),
      );
      expect(await dump(other), before);
    }

    List rows(String table) => (good['tables'] as Map)[table] as List;

    test('cut off', () async {
      final s = jsonEncode(good);
      await refused(s.substring(0, s.length ~/ 2));
    });
    test('some other JSON', () => refused('{"hello": 1}'));
    test('not an object', () => refused('[1, 2]'));
    test('newer database version', () async {
      good['schema'] = 99;
      await refused(jsonEncode(good));
    });
    test('current schema missing a defaulted column', () async {
      for (final r in rows('exercises')) {
        (r as Map).remove('tier');
      }
      await refused(jsonEncode(good));
    });
    test('missing table', () async {
      (good['tables'] as Map).remove('session_sets');
      await refused(jsonEncode(good));
    });
    test('unknown column', () async {
      (rows('session_sets').first as Map)['x) VALUES (1'] = 1;
      await refused(jsonEncode(good));
    });
    test('wrong type', () async {
      (rows('session_sets').first as Map)['reps'] = 'eight';
      await refused(jsonEncode(good));
    });
    test('required value missing', () async {
      (rows('workout_sessions').first as Map).remove('started_at');
      await refused(jsonEncode(good));
    });
    test('link to a row that is not there', () async {
      (rows('session_sets').first as Map)['exercise_id'] = 999999;
      await refused(jsonEncode(good));
    });
    test('the same id twice', () async {
      rows('session_sets').add(rows('session_sets').first);
      await refused(jsonEncode(good));
    });
  });
}
