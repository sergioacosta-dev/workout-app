import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/screens/history/history_screen.dart';
import 'package:workout_app/theme/app_theme.dart';

late AppDatabase db;

Future<void> _setUp(WidgetTester t) async {
  await t.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
  });
}

Future<void> _tearDown(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(db.close);
}

Future<void> _pump(WidgetTester t) async {
  await t.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(theme: AppTheme.dark(), home: const HistoryScreen()),
    ),
  );
  for (var i = 0; i < 5; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<int> _routine(String name) => db.routineDao.createRoutine(
  name: name,
  description: 'd',
  style: 'weightlifting',
  goal: 'Build muscle',
  level: 'Beginner',
  equipment: 'None',
  estimatedMinutes: 30,
);

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('empty history shows the empty message', (t) async {
    await _setUp(t);
    await _pump(t);
    expect(
      find.text(
        'No workouts logged yet.\nComplete a routine to see your history here.',
      ),
      findsOneWidget,
    );
    await _tearDown(t);
  });

  testWidgets('rows show name, minutes and sets', (t) async {
    await _setUp(t);
    await t.runAsync(() async {
      final rid = await _routine('Leg Day');
      final sid = await db.sessionDao.startSession(rid);
      final ex = (await db.select(db.exercisesTable).get()).first.id;
      await db.sessionDao.logSet(
        sessionId: sid,
        exerciseId: ex,
        setNumber: 1,
        reps: 5,
      );
      await db.sessionDao.logSet(
        sessionId: sid,
        exerciseId: ex,
        setNumber: 2,
        reps: 5,
      );
      await db.sessionDao.completeSession(sid);
    });
    await _pump(t);
    expect(find.text('Leg Day'), findsOneWidget);
    expect(find.text('0m'), findsOneWidget);
    expect(find.textContaining('2 sets'), findsOneWidget);
    expect(find.textContaining('Today'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('deleted routine shows Workout', (t) async {
    await _setUp(t);
    await t.runAsync(() async {
      await db.customStatement('PRAGMA foreign_keys = OFF');
      final sid = await db.sessionDao.startSession(9999);
      await db.sessionDao.completeSession(sid);
    });
    await _pump(t);
    expect(find.text('Workout'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('history provider re-queries after the screen is left', (
    t,
  ) async {
    await _setUp(t);
    Future<void> addSession() => db.sessionDao
        .startSession(1)
        .then((id) => db.sessionDao.completeSession(id));
    await t.runAsync(() async {
      await _routine('Leg Day');
      await addSession();
    });
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await t.runAsync(() async {
      // Listen like the screen does, then stop listening (leave the screen).
      final sub = container.listen(historySessionsProvider, (_, _) {});
      expect((await container.read(historySessionsProvider.future)).length, 1);
      sub.close();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await addSession();
      expect((await container.read(historySessionsProvider.future)).length, 2);
    });
    await _tearDown(t);
  });

  testWidgets('a row query failure is logged and shows Workout', (t) async {
    await _setUp(t);
    await t.runAsync(() async {
      final rid = await _routine('Leg Day');
      final sid = await db.sessionDao.startSession(rid);
      await db.sessionDao.completeSession(sid);
    });
    final logged = <String>[];
    final orig = debugPrint;
    debugPrint = (String? m, {int? wrapWidth}) => logged.add(m ?? '');
    try {
      // List loads first, then the DB goes away before rows query.
      await t.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const HistoryScreen(),
          ),
        ),
      );
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.runAsync(db.close);
      await t.pump();
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump();
      expect(find.text('Workout'), findsOneWidget);
      expect(logged.where((m) => m.contains('HistoryScreen')), isNotEmpty);
    } finally {
      debugPrint = orig;
    }
    await t.pumpWidget(const SizedBox());
  });
}
