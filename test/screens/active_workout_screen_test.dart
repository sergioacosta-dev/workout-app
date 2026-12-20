import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/domain/weight_units.dart';
import 'package:workout_app/screens/workout/active_workout_screen.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/rep_stepper.dart';
import 'package:workout_app/widgets/rest_view.dart';

const _squat = 'Barbell Squat'; // barbell, reps-based
const _plank = 'Plank'; // equipment none, hold

/// (exercise name, sets, reps, durationSec)
typedef _Row = (String, int, int?, int?);

late AppDatabase db;

Future<int> _exId(String name) async =>
    (await db.exerciseDao.getAllExercises()).firstWhere((e) => e.name == name).id;

/// Fresh seeded DB plus a routine built from [rows]; returns the routine id.
Future<int> _setUpDb(WidgetTester t, List<_Row> rows,
    {String name = 'Leg Day', String style = 'weightlifting'}) async {
  return (await t.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    final id = await db.routineDao.createRoutine(
      name: name,
      description: '',
      style: style,
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
    for (var i = 0; i < rows.length; i++) {
      final (name, sets, reps, dur) = rows[i];
      await db.routineDao.addExerciseToRoutine(
        routineId: id,
        exerciseId: await _exId(name),
        sortOrder: i,
        sets: sets,
        reps: reps,
        durationSec: dur,
        restSec: 60,
      );
    }
    return id;
  }))!;
}

/// Lets real-async DB work finish, then rebuilds.
Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
  }
}

/// [pushed]: start at '/' and push the screen, as the app does, so a
/// system back press has a route to pop to.
Future<void> _pumpScreen(WidgetTester t, int routineId,
    {bool pushed = false, String? equipment}) async {
  t.view.physicalSize = const Size(320, 700);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  if (equipment != null) {
    await t.runAsync(
        () => db.placeDao.saveHome(OwnedEquipment.decode(equipment)));
  }
  final router = GoRouter(
    initialLocation: pushed ? '/' : '/w',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('home')),
      GoRoute(
        path: '/assessment/rate/:sessionId',
        builder: (_, s) => Text(
            'rate ${s.pathParameters['sessionId']} level ${s.uri.queryParameters['level']}'),
      ),
      GoRoute(
        path: '/summary/:sessionId',
        builder: (_, s) => Text('summary ${s.pathParameters['sessionId']}'),
      ),
      GoRoute(
        path: '/w',
        builder: (_, _) => ActiveWorkoutScreen(routineId: routineId),
      ),
    ],
  );
  await t.pumpWidget(ProviderScope(
    overrides: [databaseProvider.overrideWithValue(db)],
    child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
  ));
  if (pushed) {
    router.push('/w');
    await t.pump();
  }
  await _settle(t);
}

/// Disposes the screen (cancelling its timers) and closes the DB.
Future<void> _tearDown(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(db.close);
}

Future<List<WorkoutSessionsTableData>> _sessions(WidgetTester t) async =>
    (await t.runAsync(() => db.select(db.workoutSessionsTable).get()))!;

Future<void> _tapText(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await _settle(t);
}

void main() {
  testWidgets('a workout that cannot open can be closed', (t) async {
    // Not pushed, as when Review opens it with `go`.
    await _pumpScreen(t, await _setUpDb(t, []));
    await t.tap(find.byTooltip('Close'));
    await t.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('tapping outside the weight field closes the keyboard on iPhone',
      (t) async {
    // The iOS decimal keypad has no Done key, so this is the only way out.
    final id = await _setUpDb(t, [(_squat, 2, 8, null)]);
    await _pumpScreen(t, id);
    await t.ensureVisible(find.byType(TextField));
    await t.tap(find.byType(TextField));
    await t.pump();
    expect(t.testTextInput.isVisible, isTrue);

    await t.tapAt(t.getCenter(find.byType(AppBar)));
    await t.pump();
    expect(t.testTextInput.isVisible, isFalse);
    await _tearDown(t);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  final squatThenPlank = <_Row>[(_squat, 2, 10, null), (_plank, 1, null, 30)];

  testWidgets('shows last time from a previous finished session and prefills the stepper',
      (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await t.runAsync(() async {
      final sid = await db.sessionDao.startSession(rid);
      final squat = await _exId(_squat);
      await db.sessionDao.logSet(
          sessionId: sid, exerciseId: squat, setNumber: 1, reps: 6, weightKg: 40);
      await db.sessionDao.logSet(
          sessionId: sid, exerciseId: squat, setNumber: 2, reps: 7, weightKg: 40);
      await db.sessionDao.completeSession(sid);
    });
    await _pumpScreen(t, rid);

    expect(find.text('Last time'), findsOneWidget);
    expect(find.text('2 x 7 reps · 88 lb'), findsOneWidget);
    expect(
        find.descendant(of: find.byType(RepStepper), matching: find.text('7')),
        findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('a timed move that is not a hold shows its time and logs it',
      (t) async {
    final rid = await _setUpDb(t, [('High Knees', 2, null, 25)]);
    await _pumpScreen(t, rid);

    expect(find.text('Go for 25s'), findsOneWidget);
    expect(find.byType(RepStepper), findsNothing);
    expect(find.textContaining('1 rep ='), findsNothing);
    await _tapText(t, 'Done set 1');
    expect(find.textContaining('Aim for'), findsNothing);
    final set = (await t.runAsync(() => db.select(db.sessionSetsTable).get()))!
        .single;
    expect(set.reps, isNull);
    expect(set.holdSec, 25);
    await _tearDown(t);
  });

  testWidgets('a timed move shows last time in seconds', (t) async {
    final rid = await _setUpDb(t, [('High Knees', 2, null, 25)]);
    await t.runAsync(() async {
      final sid = await db.sessionDao.startSession(rid);
      await db.sessionDao.logSet(
          sessionId: sid,
          exerciseId: await _exId('High Knees'),
          setNumber: 1,
          holdSec: 20);
      await db.sessionDao.completeSession(sid);
    });
    await _pumpScreen(t, rid);
    expect(find.text('20s'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('a rep move says what one rep is, per side when one-sided',
      (t) async {
    final rid = await _setUpDb(t, [('Split Squat', 1, 10, null)]);
    await _pumpScreen(t, rid);
    expect(find.textContaining('1 rep ='), findsOneWidget);
    expect(find.textContaining('Do the target on each side'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('hides the last-time card with no history', (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await _pumpScreen(t, rid);

    expect(find.text('Leg Day'), findsOneWidget);
    expect(find.text(_squat), findsOneWidget);
    expect(find.text('Last time'), findsNothing);
    expect(
        find.descendant(of: find.byType(RepStepper), matching: find.text('10')),
        findsOneWidget);
    expect(find.byType(TextField), findsOneWidget); // weight: barbell
    expect(find.text('00:00'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    expect(find.text('00:02'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('done set advances the set dots and shows the rest view', (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await _pumpScreen(t, rid);
    expect(find.byKey(const Key('dot-current')), findsOneWidget);
    expect(find.byKey(const Key('dot-done')), findsNothing);

    await _tapText(t, 'Done set 1');

    expect(find.byType(RestView), findsOneWidget);
    expect(find.byType(RepStepper), findsNothing);
    expect(find.text('$_squat · set 2'), findsOneWidget);
    expect(find.text('Aim for 10+ reps'), findsOneWidget);
    final sid = (await _sessions(t)).single.id;
    final sets = (await t.runAsync(() => db.sessionDao.getSetsForSession(sid)))!;
    expect(sets.single.reps, 10);

    await t.pump(const Duration(seconds: 61)); // rest runs out
    expect(find.byType(RestView), findsNothing);
    expect(find.byKey(const Key('dot-done')), findsOneWidget);
    expect(find.text('Done set 2'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('skipping rest returns to the exercise view', (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await _pumpScreen(t, rid);
    for (var i = 0; i < 2; i++) {
      await t.tap(find.byTooltip('More'));
      await t.pump();
    }
    await _tapText(t, 'Done set 1');
    expect(find.text('Aim for 12+ reps'), findsOneWidget);

    await _tapText(t, 'Skip rest');

    expect(find.byType(RestView), findsNothing);
    expect(find.text('Done set 2'), findsOneWidget);
    expect(
        find.descendant(of: find.byType(RepStepper), matching: find.text('12')),
        findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('non-finite weight is rejected and nothing is logged', (t) async {
    final rid = await _setUpDb(t, [(_squat, 1, 8, null)]);
    await _pumpScreen(t, rid);
    await t.enterText(find.byType(TextField), 'NaN');
    await _tapText(t, 'Finish workout');
    expect(find.text('Enter a valid weight'), findsOneWidget);
    final sets = await t.runAsync(() => db.select(db.sessionSetsTable).get());
    expect(sets, isEmpty);
    await _tearDown(t);
  });

  testWidgets('hold exercise shows hold text and no stepper', (t) async {
    final rid = await _setUpDb(t, [(_plank, 1, null, 30), (_squat, 1, 8, null)]);
    await _pumpScreen(t, rid);

    expect(find.text(_plank), findsOneWidget);
    expect(find.text('Hold for 30s'), findsOneWidget);
    expect(find.byType(RepStepper), findsNothing);
    expect(find.byType(TextField), findsNothing); // equipment none
    await _tearDown(t);
  });

  testWidgets('quit after one logged set completes the session', (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await _pumpScreen(t, rid);
    await _tapText(t, 'Done set 1');
    await t.tap(find.byIcon(Icons.close));
    await t.pump();
    expect(find.text('Keep going'), findsOneWidget);

    await _tapText(t, 'End workout');

    expect(find.text('home'), findsOneWidget);
    final sid = (await _sessions(t)).single.id;
    final s = await t.runAsync(() => db.sessionDao.getSession(sid));
    expect(s!.completedAt, isNotNull);
    await _tearDown(t);
  });

  testWidgets('quit with zero sets deletes the session', (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await _pumpScreen(t, rid);
    expect(await _sessions(t), hasLength(1));
    await t.tap(find.byIcon(Icons.close));
    await t.pump();

    await _tapText(t, 'End workout');

    expect(find.text('home'), findsOneWidget);
    expect(await _sessions(t), isEmpty);
    await _tearDown(t);
  });

  testWidgets('finishing the last set navigates to the summary', (t) async {
    final rid = await _setUpDb(t, [(_squat, 1, 8, null), (_plank, 1, null, 30)]);
    await _pumpScreen(t, rid);
    await _tapText(t, 'Done set 1'); // last squat set rests before the plank
    expect(find.text('$_plank · set 1'), findsOneWidget);
    expect(find.textContaining('Aim for'), findsNothing); // hold: no hint
    await _tapText(t, 'Skip rest');
    expect(find.text(_plank), findsOneWidget);

    await _tapText(t, 'Finish workout');

    final sid = (await _sessions(t)).single.id;
    expect(find.text('summary $sid'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('renders without overflow at text scale 1.3', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final rid = await _setUpDb(t, squatThenPlank);
    await t.runAsync(() async {
      final sid = await db.sessionDao.startSession(rid);
      await db.sessionDao.logSet(
          sessionId: sid, exerciseId: await _exId(_squat), setNumber: 1,
          reps: 8, weightKg: 102.5);
      await db.sessionDao.completeSession(sid);
    });
    await _pumpScreen(t, rid);
    await t.tap(find.byTooltip('Instructions'));
    await t.pump();
    expect(t.takeException(), isNull);

    await _tapText(t, 'Done set 1');
    expect(find.byType(RestView), findsOneWidget);
    expect(t.takeException(), isNull);
    await _tearDown(t);
  });

  testWidgets('double tap on done set logs one set', (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await _pumpScreen(t, rid);
    await t.tap(find.text('Done set 1'));
    await t.tap(find.text('Done set 1'));
    await _settle(t);

    final sid = (await _sessions(t)).single.id;
    final sets = (await t.runAsync(() => db.sessionDao.getSetsForSession(sid)))!;
    expect(sets, hasLength(1));
    expect(find.byType(RestView), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('double tap on the final set logs one set and finishes', (t) async {
    final rid = await _setUpDb(t, [(_squat, 1, 8, null)]);
    await _pumpScreen(t, rid);
    await t.tap(find.text('Finish workout'));
    await t.tap(find.text('Finish workout'));
    await _settle(t);

    final sid = (await _sessions(t)).single.id;
    final sets = (await t.runAsync(() => db.sessionDao.getSetsForSession(sid)))!;
    expect(sets, hasLength(1));
    expect(find.text('summary $sid'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('back press after one set asks, then ending completes the session',
      (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await _pumpScreen(t, rid, pushed: true);
    await _tapText(t, 'Done set 1');

    await t.binding.handlePopRoute();
    await t.pump();
    expect(find.text('Keep going'), findsOneWidget);
    await _tapText(t, 'End workout');

    expect(find.text('home'), findsOneWidget);
    final sid = (await _sessions(t)).single.id;
    final s = await t.runAsync(() => db.sessionDao.getSession(sid));
    expect(s!.completedAt, isNotNull);
    await _tearDown(t);
  });

  testWidgets('back press with zero sets and ending deletes the session',
      (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await _pumpScreen(t, rid, pushed: true);
    expect(await _sessions(t), hasLength(1));

    await t.binding.handlePopRoute();
    await t.pump();
    await _tapText(t, 'End workout');

    expect(find.text('home'), findsOneWidget);
    expect(await _sessions(t), isEmpty);
    await _tearDown(t);
  });

  testWidgets('back press then keep going stays on the workout', (t) async {
    final rid = await _setUpDb(t, squatThenPlank);
    await _pumpScreen(t, rid, pushed: true);

    await t.binding.handlePopRoute();
    await t.pump();
    await _tapText(t, 'Keep going');

    expect(find.text('Done set 1'), findsOneWidget);
    expect(find.text('home'), findsNothing);
    await _tearDown(t);
  });

  group('dumbbell prompt', () {
    final owner = OwnedEquipment(dumbbellsKg: {4.54: 2, 11.34: 1, 15.88: 1});
    const pair = 'Dumbbell Bench Press'; // requiredQty 2
    const single = 'Dumbbell Row'; // requiredQty 1

    String weightField(WidgetTester t) => t
        .widget<TextField>(find.widgetWithText(TextField, 'Weight (lb, optional)'))
        .controller!
        .text;

    testWidgets('a pair move names the lightest pair and prefills the field',
        (t) async {
      final rid = await _setUpDb(t, [(pair, 1, 10, null)]);
      await _pumpScreen(t, rid, equipment: owner.encode());
      expect(find.text('USE THE 10 lb PAIR'), findsOneWidget);
      expect(weightField(t), '10');
      await _tearDown(t);
    });

    testWidgets('a one-sided move starts with the lightest, then steps up',
        (t) async {
      final rid = await _setUpDb(t, [(single, 1, 8, null)]);
      await _pumpScreen(t, rid, equipment: owner.encode());
      expect(find.text('USE THE 10 lb'), findsOneWidget);
      await _tearDown(t);

      final rid2 = await _setUpDb(t, [(single, 2, 8, null)]);
      await t.runAsync(() async {
        final sid = await db.sessionDao.startSession(rid2);
        final id = await _exId(single);
        for (var i = 1; i <= 2; i++) {
          await db.sessionDao.logSet(
              sessionId: sid,
              exerciseId: id,
              setNumber: i,
              reps: 10,
              weightKg: 4.54);
        }
        await db.sessionDao.completeSession(sid);
      });
      await _pumpScreen(t, rid2, equipment: owner.encode());
      expect(find.text('USE THE 25 lb'), findsOneWidget);
      expect(weightField(t), '25');
      await _tearDown(t);
    });

    testWidgets('typing 25 lb logs about 11.34 kg', (t) async {
      final rid = await _setUpDb(t, [(single, 1, 8, null)]);
      await _pumpScreen(t, rid, equipment: owner.encode());
      await t.enterText(
          find.widgetWithText(TextField, 'Weight (lb, optional)'), '25');
      await _tapText(t, 'Finish workout');
      final sets = (await t.runAsync(() => db.select(db.sessionSetsTable).get()))!;
      expect(sets.single.weightKg, closeTo(11.34, 0.01));
      await _tearDown(t);
    });

    testWidgets('legacy dumbbells say choose a weight and leave the field empty',
        (t) async {
      final rid = await _setUpDb(t, [(single, 1, 8, null)]);
      await _pumpScreen(t, rid, equipment: '{"Dumbbells":2}');
      expect(find.text('Choose a weight'), findsOneWidget);
      expect(weightField(t), '');
      await _tearDown(t);
    });

    testWidgets('two-handed move with only singles says choose a weight',
        (t) async {
      final rid = await _setUpDb(t, [(pair, 1, 10, null)]);
      await _pumpScreen(t, rid,
          equipment: OwnedEquipment(dumbbellsKg: {11.34: 1}).encode());
      expect(find.text('Choose a weight'), findsOneWidget);
      await _tearDown(t);
    });

    testWidgets('hold and barbell exercises show no dumbbell prompt', (t) async {
      final rid = await _setUpDb(t, [(_squat, 1, 10, null), (_plank, 1, null, 30)]);
      await _pumpScreen(t, rid, equipment: owner.encode());
      expect(find.byKey(const ValueKey('dumbbell-prompt')), findsNothing);
      await _tearDown(t);
    });

    testWidgets('a timed dumbbell move names the pair and logs the weight', (
        t) async {
      final rid = await _setUpDb(t, [("Farmer's Carry", 1, null, 30)]);
      await _pumpScreen(t, rid, equipment: owner.encode());
      expect(find.text('USE THE 10 lb PAIR'), findsOneWidget);
      expect(weightField(t), '10');
      await _tapText(t, 'Finish workout');
      final sets = (await t.runAsync(() => db.select(db.sessionSetsTable).get()))!;
      expect(sets.single.weightKg, closeTo(4.54, 0.01));
      expect(sets.single.holdSec, 30);
      expect(sets.single.reps, isNull);
      await _tearDown(t);
    });

    testWidgets('an absurd weight on a timed dumbbell move is rejected', (
        t) async {
      final rid = await _setUpDb(t, [("Farmer's Carry", 1, null, 30)]);
      await _pumpScreen(t, rid, equipment: owner.encode());
      await t.enterText(
          find.widgetWithText(TextField, 'Weight (lb, optional)'), '9999');
      await _tapText(t, 'Finish workout');
      expect(find.text('Enter a valid weight'), findsOneWidget);
      final sets = (await t.runAsync(() => db.select(db.sessionSetsTable).get()))!;
      expect(sets, isEmpty);
      await _tearDown(t);
    });

    testWidgets('kg unit relabels and prefills without changing logged kg',
        (t) async {
      final rid = await _setUpDb(t, [(pair, 1, 10, null)]);
      final kgOwner = owner.copyWith(unit: WeightUnit.kg);
      await _pumpScreen(t, rid, equipment: kgOwner.encode());
      expect(find.text('USE THE 4.5 kg PAIR'), findsOneWidget);
      final field = find.widgetWithText(TextField, 'Weight (kg, optional)');
      expect(t.widget<TextField>(field).controller!.text, '4.5');
      await t.enterText(field, '4.54');
      await _tapText(t, 'Finish workout');
      final sets = (await t.runAsync(() => db.select(db.sessionSetsTable).get()))!;
      expect(sets.single.weightKg, closeTo(4.54, 0.001));
      await _tearDown(t);
    });
  });

  group('rep range', () {
    testWidgets('a 10-rep exercise shows Target 8–12 reps and the stepper starts at 10',
        (t) async {
      final rid = await _setUpDb(t, [(_squat, 2, 10, null)]);
      await _pumpScreen(t, rid);
      expect(find.text('Target 8–12 reps'), findsOneWidget);
      expect(t.widget<RepStepper>(find.byType(RepStepper)).value, 10);
      await _tearDown(t);
    });

    testWidgets('a hold exercise shows no rep range', (t) async {
      final rid = await _setUpDb(t, [(_plank, 1, null, 30)]);
      await _pumpScreen(t, rid);
      expect(find.textContaining('Target'), findsNothing);
      await _tearDown(t);
    });
  });

  group('assessment routines', () {
    testWidgets('finishing an assessment workout goes to the rating screen',
        (t) async {
      final rid = await _setUpDb(t, [(_squat, 1, 10, null)],
          name: 'Starting level - Level 2', style: 'assessment');
      await _pumpScreen(t, rid);
      await _tapText(t, 'Finish workout');
      final sessions = await _sessions(t);
      expect(find.text('rate ${sessions.single.id} level 2'), findsOneWidget);
      await _tearDown(t);
    });

    testWidgets('a normal workout still goes to the summary', (t) async {
      final rid = await _setUpDb(t, [(_squat, 1, 10, null)]);
      await _pumpScreen(t, rid);
      await _tapText(t, 'Finish workout');
      final sessions = await _sessions(t);
      expect(find.text('summary ${sessions.single.id}'), findsOneWidget);
      await _tearDown(t);
    });
  });

  group('stepper after reaching the top', () {
    final owner = OwnedEquipment(dumbbellsKg: {4.54: 2, 11.34: 1, 15.88: 1});

    Future<int> lastSession(WidgetTester t, int reps) async {
      final rid = await _setUpDb(t, [('Dumbbell Row', 2, 8, null)]);
      await t.runAsync(() async {
        final sid = await db.sessionDao.startSession(rid);
        final id = await _exId('Dumbbell Row');
        for (var i = 1; i <= 2; i++) {
          await db.sessionDao.logSet(
              sessionId: sid,
              exerciseId: id,
              setNumber: i,
              reps: reps,
              weightKg: 4.54);
        }
        await db.sessionDao.completeSession(sid);
      });
      return rid;
    }

    testWidgets('after hitting target + 2 the weight steps up but reps restart at the target',
        (t) async {
      final rid = await lastSession(t, 10);
      await _pumpScreen(t, rid, equipment: owner.encode());
      expect(find.text('USE THE 25 lb'), findsOneWidget);
      expect(t.widget<RepStepper>(find.byType(RepStepper)).value, 8);
      await _tearDown(t);
    });

    testWidgets('without reaching the top the stepper still starts at last time',
        (t) async {
      final rid = await lastSession(t, 9);
      await _pumpScreen(t, rid, equipment: owner.encode());
      expect(find.text('USE THE 10 lb'), findsOneWidget);
      expect(t.widget<RepStepper>(find.byType(RepStepper)).value, 9);
      await _tearDown(t);
    });
  });

  group('weight field limit', () {
    testWidgets('an absurd weight is rejected and nothing is logged', (t) async {
      final rid = await _setUpDb(t, [(_squat, 1, 10, null)]);
      await _pumpScreen(t, rid);
      await t.enterText(find.byType(TextField), '9999');
      await _tapText(t, 'Finish workout');
      expect(find.text('Enter a valid weight'), findsOneWidget);
      final sets = (await t.runAsync(() => db.select(db.sessionSetsTable).get()))!;
      expect(sets, isEmpty);
      await _tearDown(t);
    });

    testWidgets('a heavy but real weight is accepted', (t) async {
      final rid = await _setUpDb(t, [(_squat, 1, 10, null)]);
      await _pumpScreen(t, rid);
      await t.enterText(find.byType(TextField), '500');
      await _tapText(t, 'Finish workout');
      final sets = (await t.runAsync(() => db.select(db.sessionSetsTable).get()))!;
      expect(sets.single.weightKg, closeTo(226.8, 0.1));
      await _tearDown(t);
    });
  });

  group('places', () {
    const row = 'Dumbbell Row';

    /// Home owns 10 lb, Gym owns 25 lb; Home is the last used place. The
    /// routine is linked to Gym.
    Future<(int, int)> setUpGymRoutine(WidgetTester t) async {
      await _setUpDb(t, [(row, 1, 8, null)]);
      return (await t.runAsync(() async {
        await db.placeDao.saveHome(OwnedEquipment(dumbbellsKg: {4.54: 1}));
        final gym = await db.placeDao.createPlace('Gym');
        await db.placeDao.updateEquipment(
            gym, OwnedEquipment(dumbbellsKg: {11.34: 1}));
        final home = (await db.placeDao.getPlaces()).first.id;
        await db.placeDao.markUsed(home);
        final rid = await db.routineDao.createRoutine(
          name: 'Gym day',
          description: '',
          style: 'mixed',
          goal: '',
          level: 'beginner',
          equipment: '',
          estimatedMinutes: 10,
          placeId: gym,
        );
        await db.routineDao.addExerciseToRoutine(
            routineId: rid, exerciseId: await _exId(row), sortOrder: 0,
            sets: 1, reps: 8);
        return (rid, gym);
      }))!;
    }

    testWidgets('a saved Gym workout uses Gym dumbbells after picking Home',
        (t) async {
      final (rid, _) = await setUpGymRoutine(t);
      await _pumpScreen(t, rid);
      expect(find.text('USE THE 25 lb'), findsOneWidget);
      await _tearDown(t);
    });

    testWidgets('a workout whose place was deleted uses the current place',
        (t) async {
      final (rid, gym) = await setUpGymRoutine(t);
      await t.runAsync(() => db.placeDao.deletePlace(gym));
      await _pumpScreen(t, rid);
      expect(find.text('USE THE 10 lb'), findsOneWidget);
      await _tearDown(t);
    });
  });

  testWidgets('a saved workout still opens and logs when its place lacks the '
      'gear', (t) async {
    // Barbell Squat in a routine, with a place that owns nothing.
    final rid = await _setUpDb(t, [(_squat, 1, 10, null)]);
    await t.runAsync(() async {
      final squat = (await db.exerciseDao.getAllExercises())
          .firstWhere((e) => e.name == _squat);
      await db.exerciseDao
          .updateExercise(squat.copyWith(equipment: 'barbell+squat rack'));
    });
    await _pumpScreen(t, rid, equipment: '{}');
    expect(find.widgetWithText(TextField, 'Weight (lb, optional)'),
        findsOneWidget);
    await _tapText(t, 'Finish workout');
    final sets =
        (await t.runAsync(() => db.select(db.sessionSetsTable).get()))!;
    expect(sets.single.reps, 10);
    await _tearDown(t);
  });

  testWidgets('a long timed row shows minutes', (t) async {
    final rid = await _setUpDb(t, [('High Knees', 1, null, 720)]);
    await _pumpScreen(t, rid);
    expect(find.text('Go for 12 min'), findsOneWidget);
    await _tearDown(t);
  });
}
