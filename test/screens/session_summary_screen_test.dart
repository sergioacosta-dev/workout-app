import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/screens/workout/session_summary_screen.dart';
import 'package:workout_app/theme/app_theme.dart';

late AppDatabase db;

/// Seeded DB with one finished session (3 sets: 10, 8 and a hold with no
/// reps); returns its id.
Future<int> _setUp(WidgetTester t) async {
  return (await t.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    final rid = await db.routineDao.createRoutine(
      name: 'Leg Day',
      description: '',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
    final ex = (await db.exerciseDao.getAllExercises()).first.id;
    final sid = await db.sessionDao.startSession(rid);
    await db.sessionDao.logSet(
      sessionId: sid,
      exerciseId: ex,
      setNumber: 1,
      reps: 10,
      weightKg: 20,
    );
    await db.sessionDao.logSet(
      sessionId: sid,
      exerciseId: ex,
      setNumber: 2,
      reps: 8,
      weightKg: 20,
    );
    await db.sessionDao.logSet(sessionId: sid, exerciseId: ex, setNumber: 3);
    await db.sessionDao.completeSession(sid);
    return sid;
  }))!;
}

Future<void> _pump(WidgetTester t, int sid) async {
  t.view.physicalSize = const Size(320, 700);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(
    initialLocation: '/summary/$sid',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('home')),
      GoRoute(path: '/history', builder: (_, _) => const Text('history')),
      GoRoute(
        path: '/summary/:sessionId',
        builder: (_, s) => SessionSummaryScreen(
          sessionId: int.parse(s.pathParameters['sessionId']!),
        ),
      ),
    ],
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
    ),
  );
  for (var i = 0; i < 5; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await t.pump();
  }
}

Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(db.close);
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('shows minutes, sets and total reps for a finished session', (
    t,
  ) async {
    final sid = await _setUp(t);
    await _pump(t, sid);

    expect(find.text('Nice work'), findsOneWidget);
    expect(find.byKey(const Key('stat-minutes')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('stat-minutes')),
        matching: find.text('0'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('stat-sets')),
        matching: find.text('3'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('stat-reps')),
        matching: find.text('18'),
      ),
      findsOneWidget,
    );
    await _close(t);
  });

  testWidgets('shows the monthly count and opens history', (t) async {
    final sid = await _setUp(t);
    await _pump(t, sid);

    expect(find.text('This month'), findsOneWidget);
    expect(find.text('1 workout'), findsOneWidget);
    await t.tap(find.text('This month'));
    await t.pumpAndSettle();
    expect(find.text('history'), findsOneWidget);
    await _close(t);
  });

  testWidgets('system back goes home', (t) async {
    final sid = await _setUp(t);
    await _pump(t, sid);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    await _close(t);
  });

  testWidgets('Done goes home', (t) async {
    final sid = await _setUp(t);
    await _pump(t, sid);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    await _close(t);
  });

  testWidgets('missing session id shows not-found and a Done button', (
    t,
  ) async {
    await _setUp(t);
    await _pump(t, 9999);

    expect(find.text('Workout not found'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    await _close(t);
  });

  testWidgets('fits at 320 px width and text scale 1.3', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final sid = await _setUp(t);
    await _pump(t, sid);

    expect(t.takeException(), isNull);
    expect(find.text('Done'), findsOneWidget);
    await _close(t);
  });

  testWidgets('a failing DB shows not found and logs the error', (t) async {
    final sid = await _setUp(t);
    await t.runAsync(db.close);
    final logged = <String>[];
    final orig = debugPrint;
    debugPrint = (String? m, {int? wrapWidth}) => logged.add(m ?? '');
    try {
      await _pump(t, sid);
      expect(find.text('Workout not found'), findsOneWidget);
      expect(
          logged.where((m) => m.contains('SessionSummaryScreen')), isNotEmpty);
    } finally {
      debugPrint = orig;
    }
    await t.pumpWidget(const SizedBox());
  });
}
