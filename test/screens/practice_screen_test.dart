import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/coaching/coaching_library.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/screens/library/practice_screen.dart';
import 'package:workout_app/services/practice_cues.dart';
import 'package:workout_app/theme/app_theme.dart';

import '../support/screen_harness.dart';

class FakeCues implements PracticeCues {
  int beeps = 0;
  final awake = <bool>[];

  @override
  Future<void> beep() async => beeps++;

  @override
  Future<void> keepAwake(bool on) async => awake.add(on);
}

const _safety = 'Move slowly. Stop if anything hurts.';

late AppDatabase db;
late FakeCues cues;
late GoRouter router;

/// Home route with the practice screen pushed on top, so Done and Back pop.
Future<void> open(WidgetTester t, String name) async {
  db = await seededDb(t);
  cues = FakeCues();
  final id = (await t.runAsync(
    () => db.exerciseDao.getAllExercises(),
  ))!.firstWhere((e) => e.name == name).id;
  t.view.physicalSize = const Size(400, 2000);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('base')),
      ),
      GoRoute(
        path: '/practice',
        builder: (_, _) => PracticeScreen(exerciseId: id),
      ),
    ],
  );
  await t.runAsync(
    () => db.placeDao.saveHome(OwnedEquipment(dumbbellsKg: {4.54: 2})),
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        practiceCuesProvider.overrideWithValue(cues),
      ],
      child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
    ),
  );
  router.push('/practice');
  await settle(t);
}

Future<void> end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero); // drift stream cleanup timer
  await t.runAsync(db.close);
}

Future<void> tapText(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await t.pump();
}

Future<void> elapse(WidgetTester t, int seconds) async {
  for (var i = 0; i < seconds; i++) {
    await t.pump(const Duration(seconds: 1));
  }
}

String countdown(WidgetTester t) =>
    t.widget<Text>(find.byKey(const ValueKey('countdown'))).data!;

/// 5 s get ready plus five 5 s reps.
const _pacedSide = 30;

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('setup shows weight advice and the safety line', (t) async {
    await open(t, 'Dumbbell Row');
    expect(find.text('Use your 10 lb dumbbell, or no weight.'), findsOneWidget);
    expect(find.text(_safety), findsOneWidget);
    expect(find.byKey(const ValueKey('timer-plus')), findsNothing);
    await end(t);
  });

  testWidgets('setup describes the reps in the order they run', (t) async {
    await open(t, 'Dumbbell Row');
    expect(
      find.text('5 slow reps: lift 1 second, hold 1, lower 3.'),
      findsOneWidget,
    );
    await end(t);
    await open(t, 'Barbell Squat');
    expect(
      find.text('5 slow reps: lower 3 seconds, hold 1, lift 1.'),
      findsOneWidget,
    );
    await end(t);
  });

  testWidgets('a press from the chest starts by lifting', (t) async {
    await open(t, 'Dumbbell Bench Press');
    expect(
      find.text('5 slow reps: lift 1 second, hold 1, lower 3.'),
      findsOneWidget,
    );
    await tapText(t, 'Start');
    await elapse(t, 5);
    expect(find.text('LIFT'), findsOneWidget);
    await end(t);
  });

  testWidgets('timer mode can be adjusted within its limits', (t) async {
    await open(t, 'Plank');
    expect(find.text('30 s'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('timer-plus')));
    await t.pump();
    expect(find.text('35 s'), findsOneWidget);
    for (var i = 0; i < 10; i++) {
      await t.tap(find.byKey(const ValueKey('timer-minus')));
      await t.pump();
    }
    expect(find.text('10 s'), findsOneWidget);
    await tapText(t, 'Start');
    await elapse(t, 5);
    expect(find.text('HOLD'), findsOneWidget);
    expect(countdown(t), '10');
    await elapse(t, 10);
    expect(find.text('Practice again'), findsOneWidget);
    await end(t);
  });

  testWidgets('paced reps start with the right phase', (t) async {
    await open(t, 'Barbell Squat');
    await tapText(t, 'Start');
    expect(find.text('GET READY'), findsOneWidget);
    expect(find.text(_safety), findsOneWidget);
    await elapse(t, 5);
    expect(find.text('LOWER'), findsOneWidget);
    expect(find.text('Rep 1 of 5'), findsOneWidget);
    await end(t);
  });

  testWidgets('two sides wait for Start, then self-check', (t) async {
    await open(t, 'Dumbbell Row');
    await tapText(t, 'Start');
    expect(find.text('Side 1 of 2'), findsOneWidget);
    await elapse(t, 5);
    expect(find.text('LIFT'), findsOneWidget);
    await elapse(t, _pacedSide - 5);
    expect(find.text('Switch sides'), findsOneWidget);
    final beeps = cues.beeps;
    await elapse(t, 10);
    expect(find.text('Switch sides'), findsOneWidget);
    expect(cues.beeps, beeps);
    await tapText(t, 'Start');
    expect(find.text('Side 2 of 2'), findsOneWidget);
    await elapse(t, _pacedSide);
    expect(find.text('Practice again'), findsOneWidget);
    expect(find.text(_safety), findsOneWidget);
    await end(t);
  });

  testWidgets('beeps on every phase change and at the end', (t) async {
    await open(t, 'Barbell Squat');
    await tapText(t, 'Start');
    await elapse(t, _pacedSide);
    expect(cues.beeps, 16);
    await end(t);
  });

  testWidgets('No shows the fix, Yes does not', (t) async {
    await open(t, 'Barbell Squat');
    await tapText(t, 'Start');
    await tapText(t, 'End early');
    final mistakes = kCoaching['Barbell Squat']!.mistakes;
    await t.tap(find.byKey(const ValueKey('check-0-no')));
    await t.tap(find.byKey(const ValueKey('check-1-yes')));
    await t.pump();
    expect(find.text(mistakes[0].fix), findsOneWidget);
    expect(find.text(mistakes[1].fix), findsNothing);
    await tapText(t, 'Practice again');
    expect(find.text('Start'), findsOneWidget);
    await end(t);
  });

  testWidgets('pause stops the clock and double taps do not speed it up', (
    t,
  ) async {
    await open(t, 'Plank');
    await tapText(t, 'Start');
    await elapse(t, 2);
    await tapText(t, 'Pause');
    await elapse(t, 10);
    expect(countdown(t), '3');
    // Two taps before the button rebuilds.
    await t.tap(find.text('Resume'));
    await t.tap(find.text('Resume'));
    await t.pump();
    await elapse(t, 1);
    expect(countdown(t), '2');
    await end(t);
  });

  testWidgets('pausing lets the screen sleep until Resume', (t) async {
    await open(t, 'Plank');
    await tapText(t, 'Start');
    expect(cues.awake, [true]);
    await tapText(t, 'Pause');
    expect(cues.awake, [true, false]);
    await tapText(t, 'Resume');
    expect(cues.awake, [true, false, true]);
    await end(t);
  });

  testWidgets('leaving the app pauses until Resume', (t) async {
    await open(t, 'Plank');
    await tapText(t, 'Start');
    await elapse(t, 2);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    final beeps = cues.beeps;
    await elapse(t, 10);
    expect(cues.beeps, beeps);
    expect(cues.awake, [true, false]);
    for (final s in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await elapse(t, 3);
    expect(countdown(t), '3');
    expect(find.text('Resume'), findsOneWidget);
    await end(t);
  });

  testWidgets('Back mid-run stops the clock and releases the screen', (
    t,
  ) async {
    await open(t, 'Barbell Squat');
    await tapText(t, 'Start');
    await elapse(t, 6);
    expect(cues.awake, [true]);
    router.pop();
    await t.pumpAndSettle();
    expect(find.text('base'), findsOneWidget);
    expect(cues.awake, [true, false]);
    final beeps = cues.beeps;
    await elapse(t, 10);
    expect(cues.beeps, beeps);
    await end(t);
  });

  testWidgets('mute silences the beeps', (t) async {
    await open(t, 'Barbell Squat');
    await tapText(t, 'Start');
    await t.tap(find.byKey(const ValueKey('mute')));
    await t.pump();
    await elapse(t, _pacedSide);
    expect(cues.beeps, 0);
    await end(t);
  });

  testWidgets('a full practice leaves the database unchanged', (t) async {
    await open(t, 'Barbell Squat');
    Future<Map<String, List<String>>> snapshot() async => (await t.runAsync(
      () async => {
        for (final table in db.allTables)
          table.actualTableName: [
            for (final row in await db.select(table).get()) '$row',
          ],
      },
    ))!;
    final before = await snapshot();
    await tapText(t, 'Start');
    await elapse(t, _pacedSide);
    await t.tap(find.byKey(const ValueKey('check-0-no')));
    await t.pump();
    await tapText(t, 'Done');
    await t.pumpAndSettle();
    expect(find.text('base'), findsOneWidget);
    expect(await snapshot(), before);
    await end(t);
  });

  testWidgets('weight advice comes from the current place and names it',
      (t) async {
    await open(t, 'Dumbbell Row');
    expect(find.text('Showing: Home'), findsOneWidget);
    // One write per runAsync: the watching screen needs a pump in between.
    final gym = (await t.runAsync(() => db.placeDao.createPlace('Gym')))!;
    await settle(t);
    await t.runAsync(
      () => db.placeDao.updateEquipment(
        gym,
        OwnedEquipment(dumbbellsKg: {11.34: 1}),
      ),
    );
    await settle(t);
    await t.runAsync(() => db.placeDao.markUsed(gym));
    await settle(t);
    expect(find.text('Use your 25 lb dumbbell, or no weight.'), findsOneWidget);
    expect(find.text('Showing: Gym'), findsOneWidget);
    await end(t);
  });
}
