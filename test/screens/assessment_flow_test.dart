import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/providers/assessment_providers.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/stats_provider.dart';
import 'package:workout_app/router.dart';
import 'package:workout_app/screens/home/home_screen.dart';
import 'package:workout_app/screens/stats/stats_screen.dart';
import 'package:workout_app/theme/app_theme.dart';

late AppDatabase db;
late GoRouter router;
late ProviderContainer container;

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> pumpApp(WidgetTester t, {String initial = '/'}) async {
  t.view.physicalSize = const Size(400, 800);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const Text('profile')),
      GoRoute(path: '/generate', builder: (_, _) => const Text('generate')),
      GoRoute(
        path: '/workout/:id',
        builder: (_, s) => Text('workout ${s.pathParameters['id']}'),
      ),
      GoRoute(
        path: '/assessment/rate/:sessionId',
        builder: (_, s) => assessmentRatingRoute(s),
      ),
    ],
  );
  container = ProviderContainer(
    overrides: [databaseProvider.overrideWithValue(db)],
  );
  addTearDown(container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
    ),
  );
  await settle(t);
}

Future<void> end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(db.close);
}

Future<void> openDb(WidgetTester t) async {
  await t.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
  });
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('fresh install offers the starting-level card', (t) async {
    await openDb(t);
    await pumpApp(t);
    expect(find.text('Find your starting level'), findsOneWidget);
    await end(t);
  });

  testWidgets('tapping the card creates an assessment routine and starts it',
      (t) async {
    await openDb(t);
    await pumpApp(t);
    await t.tap(find.text('Find your starting level'));
    await settle(t);
    final routines = (await t.runAsync(() => db.routineDao.getAllRoutines()))!;
    final r = routines.single;
    expect(r.style, 'assessment');
    expect(r.source, 'assessment');
    expect(r.name, 'Starting level - Level 1');
    final rows =
        (await t.runAsync(() => db.routineDao.getRoutineExercises(r.id)))!;
    expect(rows, hasLength(6));
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/workout/${r.id}',
    );
    await end(t);
  });

  testWidgets('assessment routines stay out of saved routines and Repeat last',
      (t) async {
    await openDb(t);
    await t.runAsync(() async {
      Future<int> make(String name, String style, String source) =>
          db.routineDao.createRoutine(
            name: name,
            description: '',
            style: style,
            goal: 'Build muscle',
            level: 'Beginner',
            equipment: 'None',
            estimatedMinutes: 20,
            source: source,
          );
      await make('My real routine', 'weightlifting', 'custom');
      final a = await make('Starting level - Level 2', 'assessment', 'assessment');
      final sid = await db.sessionDao.startSession(a);
      await db.sessionDao.completeSession(sid);
    });
    await pumpApp(t);
    expect(find.text('My real routine'), findsOneWidget);
    expect(find.text('Starting level - Level 2'), findsNothing);
    expect(find.text('Repeat last'), findsNothing);
    await end(t);
  });

  testWidgets('a settled level hides the card', (t) async {
    await openDb(t);
    await t.runAsync(
      () => db.assessmentDao.insertAttempt(level: 2, rating: 3, settled: true),
    );
    await pumpApp(t);
    expect(find.text('Find your starting level'), findsNothing);
    expect(find.textContaining('Try level'), findsNothing);
    await end(t);
  });

  testWidgets('rating just right settles and shows the level', (t) async {
    await openDb(t);
    await pumpApp(t, initial: '/assessment/rate/1?level=1');
    expect(find.text('Too easy'), findsOneWidget);
    await t.tap(find.text('Just right'));
    await settle(t);
    final settled = (await t.runAsync(() => db.assessmentDao.latestSettled()))!;
    expect(settled.level, 1);
    expect(settled.rating, 3);
    expect(find.text('Your level: 1'), findsOneWidget);
    await end(t);
  });

  testWidgets('rating too easy records an attempt and the card offers level 2',
      (t) async {
    await openDb(t);
    await pumpApp(t, initial: '/assessment/rate/1?level=1');
    await t.tap(find.text('Too easy'));
    await settle(t);
    expect(await t.runAsync(() => db.assessmentDao.latestSettled()), isNull);
    expect((await t.runAsync(() => db.assessmentDao.currentRun()))!, hasLength(1));
    expect(find.textContaining('Level 2'), findsWidgets);
    router.go('/');
    await settle(t);
    expect(find.text('Try level 2'), findsOneWidget);
    await end(t);
  });

  testWidgets('rating barely finished at level 3 offers an easier level',
      (t) async {
    await openDb(t);
    await pumpApp(t, initial: '/assessment/rate/1?level=3');
    await t.tap(find.text('Barely finished'));
    await settle(t);
    router.go('/');
    await settle(t);
    expect(find.text('Try an easier level'), findsOneWidget);
    await end(t);
  });

  testWidgets('abandoning records nothing and the card offers the same level',
      (t) async {
    await openDb(t);
    await t.runAsync(() async {
      // An assessment routine with a started-and-quit session, no rating.
      final r = await db.routineDao.createRoutine(
        name: 'Starting level - Level 1',
        description: '',
        style: 'assessment',
        goal: 'Assessment',
        level: 'Beginner',
        equipment: 'None',
        estimatedMinutes: 10,
        source: 'assessment',
      );
      final sid = await db.sessionDao.startSession(r);
      await db.sessionDao.finishEarly(sid);
    });
    await pumpApp(t);
    expect(find.text('Find your starting level'), findsOneWidget);
    expect((await t.runAsync(() => db.assessmentDao.currentRun()))!, isEmpty);
    await end(t);
  });

  testWidgets('the Stats tab retakes at the settled level', (t) async {
    await openDb(t);
    await t.runAsync(
      () => db.assessmentDao.insertAttempt(level: 3, rating: 3, settled: true),
    );
    await pumpApp(t, initial: '/stats');
    await t.tap(find.byKey(const ValueKey('retake-level')));
    await settle(t);
    final routines = (await t.runAsync(() => db.routineDao.getAllRoutines()))!;
    expect(routines.single.name, 'Starting level - Level 3');
    expect(router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/workout/${routines.single.id}');
    await end(t);
  });


  testWidgets('tapping the card twice reuses one assessment routine', (t) async {
    await openDb(t);
    await pumpApp(t);
    await t.tap(find.text('Find your starting level'));
    await settle(t);
    router.go('/');
    await settle(t);
    await t.tap(find.text('Find your starting level'));
    await settle(t);
    final routines = (await t.runAsync(() => db.routineDao.getAllRoutines()))!;
    expect(routines, hasLength(1));
    expect(
      (await t.runAsync(() => db.routineDao.getRoutineExercises(routines.single.id)))!,
      hasLength(6),
    );
    await end(t);
  });

  testWidgets('a retake in progress continues at the offered level', (t) async {
    await openDb(t);
    await t.runAsync(() async {
      await db.assessmentDao.insertAttempt(level: 2, rating: 3, settled: true);
      // A retake run: level 2 rated too easy, so level 3 is on offer.
      await db.assessmentDao.insertAttempt(level: 2, rating: 1, settled: false);
    });
    await pumpApp(t, initial: '/stats');
    expect(find.text('Continue starting level'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('retake-level')));
    await settle(t);
    final routines = (await t.runAsync(() => db.routineDao.getAllRoutines()))!;
    expect(routines.single.name, 'Starting level - Level 3');
    await end(t);
  });

  testWidgets('settling refreshes the stats prior', (t) async {
    await openDb(t);
    await pumpApp(t, initial: '/assessment/rate/1?level=3');
    expect((await container.read(statsProvider.future)).assessedLevel, isNull);
    await t.tap(find.text('Just right'));
    await settle(t);
    final s = await t.runAsync(() => container.read(statsProvider.future));
    expect(s!.assessedLevel, 3);
    await end(t);
  });


  testWidgets('Android back cannot discard an unrated assessment', (t) async {
    await openDb(t);
    await pumpApp(t, initial: '/assessment/rate/1?level=2');
    await t.binding.handlePopRoute();
    await settle(t);
    expect(find.text('How did that feel?'), findsOneWidget);
    expect((await t.runAsync(() => db.assessmentDao.currentRun()))!, isEmpty);
    await end(t);
  });

  testWidgets('after rating, Android back returns home', (t) async {
    await openDb(t);
    await pumpApp(t, initial: '/assessment/rate/1?level=2');
    await t.tap(find.text('Just right'));
    await settle(t);
    await t.binding.handlePopRoute();
    await settle(t);
    expect(router.routerDelegate.currentConfiguration.last.matchedLocation, '/');
    await end(t);
  });

  testWidgets('finishing the next level asks for a fresh rating', (t) async {
    await openDb(t);
    await pumpApp(t, initial: '/assessment/rate/1?level=1');
    await t.tap(find.text('Too easy'));
    await settle(t);
    // The level 2 workout is pushed over the level 1 rating screen, then
    // finishing it goes to the same route pattern again.
    await t.tap(find.text('Start Level 2'));
    await settle(t);
    router.go('/assessment/rate/2?level=2');
    await settle(t);
    expect(find.text('How did that feel?'), findsOneWidget);
    await t.tap(find.text('Too easy'));
    await settle(t);
    final run = (await t.runAsync(() => db.assessmentDao.currentRun()))!;
    expect(run.map((a) => a.level), [1, 2]);
    expect(find.text('Start Level 3'), findsOneWidget);
    await end(t);
  });

  testWidgets('state provider: not started, offer, settled', (t) async {
    await openDb(t);
    await pumpApp(t);
    expect(await t.runAsync(() => container.read(assessmentStateProvider.future)),
        isA<NotStarted>());
    await t.runAsync(
      () => db.assessmentDao.insertAttempt(level: 1, rating: 1, settled: false),
    );
    container.invalidate(assessmentStateProvider);
    final offer = await t.runAsync(
        () => container.read(assessmentStateProvider.future)) as Offer;
    expect(offer.level, 2);
    expect(offer.easier, isFalse);
    await t.runAsync(
      () => db.assessmentDao.insertAttempt(level: 2, rating: 3, settled: true),
    );
    container.invalidate(assessmentStateProvider);
    final settled = await t.runAsync(
        () => container.read(assessmentStateProvider.future)) as Settled;
    expect(settled.level, 2);
    await end(t);
  });
}
