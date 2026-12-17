import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/weight_units.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/history_provider.dart';
import 'package:workout_app/providers/stats_provider.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer c;
  late int routine;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    routine = await db.routineDao.createRoutine(
      name: 'r', description: '', style: 'weightlifting', goal: '',
      level: 'Beginner', equipment: 'None', estimatedMinutes: 30,
    );
    c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(db)]);
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });

  Future<void> workout() async {
    final ex = (await db.exerciseDao.getAllExercises()).first;
    final sid = await db.sessionDao.startSession(routine);
    await db.sessionDao
        .logSet(sessionId: sid, exerciseId: ex.id, setNumber: 1, reps: 10);
    await db.sessionDao.completeSession(sid);
  }

  test('empty history, pounds with no profile', () async {
    final h = await c.read(historyProvider.future);
    expect(h.hasHistory, isFalse);
    expect(h.unit, WeightUnit.lb);
    expect(h.points.length, 12);
    expect(h.bests, isEmpty);
  });

  test('invalidating the stats refreshes history, and they agree', () async {
    final sub = c.listen(historyProvider, (_, _) {});
    await c.read(historyProvider.future);
    await workout();
    c.invalidate(statsProvider);
    final h = await c.read(historyProvider.future);
    final s = await c.read(statsProvider.future);
    expect(h.hasHistory, isTrue);
    expect(h.totals.sets, 1);
    for (final k in s.stats.keys) {
      expect(h.points.last.stats[k], closeTo(s.stats[k]!, 0.01));
    }
    sub.close();
  });

  test('the unit comes from the profile', () async {
    await db.userProfileDao.saveProfile(
      goal: '', why: '', level: 'Beginner', equipment: '{"_unit":"kg"}',
      stylePref: 'mixed', timePref: '30 min',
    );
    expect((await c.read(historyProvider.future)).unit, WeightUnit.kg);
  });
}
