import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/stat_mapping.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/stats_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/screens/home/home_screen.dart';
import 'package:workout_app/widgets/routine_card.dart';
import 'package:workout_app/theme/app_theme.dart';

late AppDatabase db;

Future<int> _addRoutine(WidgetTester t, String name) async =>
    (await t.runAsync(() => db.routineDao.createRoutine(
          name: name,
          description: 'desc',
          style: 'weightlifting',
          goal: 'Build muscle',
          level: 'Beginner',
          equipment: 'None',
          estimatedMinutes: 30,
        )))!;

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pump(WidgetTester t,
    {double scale = 1.0, StatsSnapshot? stats}) async {
  t.view.physicalSize = const Size(320, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
    GoRoute(path: '/generate', builder: (_, _) => const Text('generate page')),
    GoRoute(path: '/profile', builder: (_, _) => const Text('profile page')),
    GoRoute(path: '/workout/:id', builder: (_, s) => Text('workout ${s.pathParameters['id']}')),
    GoRoute(path: '/stats', builder: (_, _) => const Text('stats page')),
  ]);
  await t.pumpWidget(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      userProfileProvider.overrideWith((ref) => Stream.value(null)),
      if (stats != null) statsProvider.overrideWith((ref) async => stats),
    ],
    child: MaterialApp.router(
      theme: AppTheme.dark(),
      routerConfig: router,
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
    ),
  ));
  await _settle(t);
}

Future<void> _tearDown(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(db.close);
}

Future<void> _setUp(WidgetTester t) async {
  await t.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
  });
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('shows the generate card and no repeat-last with no history', (t) async {
    await _setUp(t);
    await _pump(t);
    expect(find.text('New workout'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Generate'), findsOneWidget);
    expect(find.text('Repeat last'), findsNothing);
    expect(find.byTooltip('Profile'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('shows repeat-last after a completed session', (t) async {
    await _setUp(t);
    final rid = await _addRoutine(t, 'Leg Day');
    await t.runAsync(() async {
      final sid = await db.sessionDao.startSession(rid);
      await db.sessionDao.completeSession(sid);
    });
    await _pump(t);
    expect(find.text('Repeat last'), findsOneWidget);
    expect(find.text('30 min'), findsWidgets);
    await t.tap(find.text('Repeat last'));
    await _settle(t);
    expect(find.text('workout $rid'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('shows saved routines and the empty state', (t) async {
    await _setUp(t);
    await _pump(t);
    expect(find.text('No saved routines yet. Generate one and save it.'), findsOneWidget);
    await _tearDown(t);

    await _setUp(t);
    await _addRoutine(t, 'Leg Day');
    await _pump(t);
    expect(find.text('Saved routines'), findsOneWidget);
    expect(find.text('Leg Day'), findsOneWidget);
    expect(find.text('No saved routines yet. Generate one and save it.'), findsNothing);
    await _tearDown(t);
  });

  testWidgets('swipe-delete still removes a routine after confirming', (t) async {
    await _setUp(t);
    await _addRoutine(t, 'Leg Day');
    await _pump(t);
    await t.drag(find.text('Leg Day'), const Offset(-400, 0));
    await _settle(t);
    await t.tap(find.text('Delete'));
    await _settle(t);
    expect(find.text('Leg Day'), findsNothing);
    final left = (await t.runAsync(() => db.routineDao.getAllRoutines()))!;
    expect(left, isEmpty);
    await _tearDown(t);
  });

  testWidgets('deleting a routine keeps its stats and hides Repeat last', (t) async {
    await _setUp(t);
    final rid = await _addRoutine(t, 'Leg Day');
    await t.runAsync(() async {
      final bench = (await db.exerciseDao.getAllExercises())
          .firstWhere((e) => e.name == 'Dumbbell Bench Press');
      final sid = await db.sessionDao.startSession(rid);
      await db.sessionDao.logSet(
          sessionId: sid,
          exerciseId: bench.id,
          setNumber: 1,
          reps: 10,
          weightKg: 20);
      await db.sessionDao.completeSession(sid);
    });
    await _pump(t);
    final container = ProviderScope.containerOf(t.element(find.byType(HomeScreen)));
    expect((await t.runAsync(() => container.read(statsProvider.future)))!.hasHistory,
        isTrue);
    await t.scrollUntilVisible(find.byType(RoutineCard), 200);
    // Built is not the same as on screen: bring it fully into view.
    await t.ensureVisible(find.byType(RoutineCard));
    await t.pumpAndSettle();
    await t.drag(find.text('Leg Day').last, const Offset(-400, 0));
    await _settle(t);
    await t.tap(find.text('Delete'));
    await _settle(t);
    expect((await t.runAsync(() => container.read(statsProvider.future)))!.hasHistory,
        isTrue);
    await _settle(t); // the refetch of "Repeat last" is real database work
    await t.pumpAndSettle();
    expect(find.text('Leg Day'), findsNothing);
    expect(find.text('Repeat last'), findsNothing);
    await _tearDown(t);
  });

  testWidgets('fits at 320 px and text scale 1.3', (t) async {
    await _setUp(t);
    final rid = await _addRoutine(t, 'L' * 60);
    await t.runAsync(() async {
      final sid = await db.sessionDao.startSession(rid);
      await db.sessionDao.completeSession(sid);
    });
    await _pump(t, scale: 1.3);
    expect(t.takeException(), isNull);
    await _tearDown(t);
  });

  StatsSnapshot snap({required bool history, List<StatKind> weak = const []}) =>
      StatsSnapshot(
        stats: {for (final k in StatKind.values) k: weak.contains(k) ? 20 : 60},
        weak: weak,
        level: 3,
        xp: 0.5,
        sessionCount: 4,
        hasHistory: history,
      );

  testWidgets('imbalance alert shows only with history and a weak stat',
      (t) async {
    const alert = 'Pull and Flex are lagging';
    for (final (s, shown) in [
      (snap(history: false, weak: StatKind.values), false),
      (snap(history: true), false),
      (snap(history: true, weak: [StatKind.pull, StatKind.flex]), true),
    ]) {
      await _setUp(t);
      await _pump(t, stats: s);
      expect(find.text(alert), shown ? findsOneWidget : findsNothing);
      await _tearDown(t);
    }
  });

  testWidgets('one weak stat reads singular', (t) async {
    await _setUp(t);
    await _pump(t, stats: snap(history: true, weak: [StatKind.core]));
    expect(find.text('Core is lagging'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('tapping the imbalance alert goes to /stats', (t) async {
    await _setUp(t);
    await _pump(t,
        stats: snap(history: true, weak: [StatKind.pull, StatKind.flex]));
    await t.tap(find.text('Pull and Flex are lagging'));
    await _settle(t);
    expect(find.text('stats page'), findsOneWidget);
    await _tearDown(t);
  });
}
