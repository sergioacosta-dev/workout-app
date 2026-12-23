import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/plan_lives.dart';
import 'package:workout_app/domain/plans.dart';
import 'package:workout_app/domain/session_generator.dart';
import 'package:workout_app/providers/activity_providers.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/routine_providers.dart';
import 'package:workout_app/screens/generate/review_workout_screen.dart';
import 'package:workout_app/screens/plans/plan_detail_screen.dart';
import 'package:workout_app/screens/plans/plan_home_card.dart';
import 'package:workout_app/screens/plans/plans_screen.dart';
import 'package:workout_app/screens/plans/start_plan_day.dart';
import 'package:workout_app/theme/app_theme.dart';

import '../support/screen_harness.dart' show settle;

late AppDatabase db;

Future<void> _setUp(WidgetTester t) async {
  await t.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    await db.userProfileDao.saveProfile(
      goal: 'Build muscle',
      why: '',
      level: 'Beginner',
      equipment: '',
      stylePref: 'mixed',
      timePref: '30 min',
    );
  });
}

Future<void> _tearDown(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero);
  await t.runAsync(db.close);
}

Future<void> _pump(WidgetTester t, Widget home) async {
  t.view.physicalSize = const Size(360, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => Scaffold(body: home)),
      GoRoute(
        path: '/plans',
        builder: (_, _) => const Text('PLAN LIST'),
      ),
      GoRoute(
        path: '/plans/:key',
        builder: (_, s) => Text('PLAN ${s.pathParameters['key']}'),
      ),
      GoRoute(
        path: '/generate/review',
        builder: (_, s) =>
            ReviewWorkoutScreen(draft: s.extra! as GenerateDraft),
      ),
      GoRoute(
        path: '/workout/:id',
        builder: (_, s) => Text('WORKOUT ${s.pathParameters['id']}'),
      ),
    ],
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
    ),
  );
  await settle(t);
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.tap(f);
  await settle(t);
  await t.pumpAndSettle();
  await settle(t);
}

Future<PlanRunsTableData?> _active(WidgetTester t) async =>
    t.runAsync<PlanRunsTableData?>(() => db.planDao.activeRun());

/// A Kickstart run with [logged] of 5 sets done on each of [steps].
Future<void> _finishKickstart(int logged, {bool finals = true}) async {
        final run = await db.planDao.startRun('kickstart');
        final exercise = (await db.exerciseDao.getAllExercises()).first.id;
        final steps = planByKey('kickstart')!.steps;
        for (var i = 0; i < steps.length; i++) {
          if (steps[i].isRest || (!finals && steps[i].isFinal)) continue;
          final id = await db.routineDao.createRoutine(
            name: 'd',
            description: '',
            style: 'mixed',
            goal: '',
            level: 'beginner',
            equipment: 'None',
            estimatedMinutes: 15,
            source: 'plan',
            planRunId: run,
            planStep: i,
          );
          await db.routineDao.addExerciseToRoutine(
            routineId: id,
            exerciseId: exercise,
            sortOrder: 0,
            sets: 5,
          );
          final session = await db.sessionDao.startSession(id);
          for (var n = 1; n <= logged; n++) {
            await db.sessionDao.logSet(
              sessionId: session,
              exerciseId: exercise,
              setNumber: n,
              reps: 5,
            );
          }
          // In the past, so the rest days between have gone by.
          await (db.update(db.workoutSessionsTable)
                ..where((r) => r.id.equals(session)))
              .write(
                WorkoutSessionsTableCompanion(
                  completedAt: Value(
                    DateTime.now().subtract(Duration(days: 30 - i)),
                  ),
                ),
              );
        }
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('the list shows every plan', (t) async {
    await _setUp(t);
    await _pump(t, const PlansScreen());
    for (final plan in kPlans) {
      await t.scrollUntilVisible(find.text(plan.name), 100);
      expect(find.text(plan.name), findsOneWidget);
    }
    await _tearDown(t);
  });

  testWidgets('start a plan, then quit it', (t) async {
    await _setUp(t);
    await _pump(t, const PlanDetailScreen(planKey: 'fat_burn'));
    expect(find.text('Day 1'), findsOneWidget);
    await _tap(t, find.text('Start plan'));
    expect((await _active(t))!.planKey, 'fat_burn');
    expect(find.text('Start Day 1'), findsOneWidget);

    await _tap(t, find.byTooltip('Plan options'));
    await _tap(t, find.text('Quit plan'));
    await _tap(t, find.widgetWithText(TextButton, 'Quit'));
    expect(await _active(t), isNull);
    expect(find.text('Start plan'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('the mode picker starts a run with that mode and shows lives', (
    t,
  ) async {
    await _setUp(t);
    await _pump(t, const PlanDetailScreen(planKey: 'kickstart'));
    expect(
      find.textContaining('No lives. Missed days just wait'),
      findsOneWidget,
    );
    await _tap(t, find.text('Standard'));
    // Kickstart is 14 days: two lives.
    expect(find.textContaining('2 lives. Each missed day'), findsOneWidget);
    await _tap(t, find.text('Start plan'));
    expect((await _active(t))!.mode, 'standard');
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == 'Lives: 2 of 2',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.favorite), findsNWidgets(2));
    await _tearDown(t);
  });

  testWidgets('a casual run shows no lives', (t) async {
    await _setUp(t);
    await t.runAsync(() => db.planDao.startRun('kickstart'));
    await _pump(t, const PlanDetailScreen(planKey: 'kickstart'));
    expect(find.byIcon(Icons.favorite), findsNothing);
    expect(find.byIcon(Icons.favorite_border), findsNothing);
    await _tearDown(t);
  });

  testWidgets('a Hardcore run says one missed day sends you back', (t) async {
    await _setUp(t);
    await t.runAsync(
      () => db.planDao.startRun('kickstart', mode: PlanMode.hardcore),
    );
    await _pump(t, const PlanDetailScreen(planKey: 'kickstart'));
    expect(
      find.textContaining('one missed day sends you back'),
      findsOneWidget,
    );
    await _tearDown(t);
  });

  testWidgets('restarting keeps the mode', (t) async {
    await _setUp(t);
    await t.runAsync(
      () => db.planDao.startRun('kickstart', mode: PlanMode.standard),
    );
    await _pump(t, const PlanDetailScreen(planKey: 'kickstart'));
    await _tap(t, find.byTooltip('Plan options'));
    await _tap(t, find.text('Restart plan'));
    await _tap(t, find.widgetWithText(TextButton, 'Restart'));
    expect((await _active(t))!.mode, 'standard');
    await _tearDown(t);
  });

  testWidgets('starting another plan asks before replacing', (t) async {
    await _setUp(t);
    await t.runAsync(() => db.planDao.startRun('kickstart'));
    await _pump(t, const PlanDetailScreen(planKey: 'fat_burn'));
    await _tap(t, find.text('Start plan'));
    expect(find.textContaining('Beginner Kickstart'), findsOneWidget);
    await _tap(t, find.text('Cancel'));
    expect((await _active(t))!.planKey, 'kickstart');
    await _tap(t, find.text('Start plan'));
    await _tap(t, find.text('Replace'));
    expect((await _active(t))!.planKey, 'fat_burn');
    await _tearDown(t);
  });

  testWidgets('starting a day opens review; saving tags it and keeps it out '
      'of Saved routines', (t) async {
    await _setUp(t);
    final run = await t.runAsync(() => db.planDao.startRun('fat_burn'));
    final gym = await t.runAsync(() async {
      await db.placeDao.createPlace('Home');
      final id = await db.placeDao.createPlace('Gym');
      await db.placeDao.markUsed(id);
      return id;
    });
    await _pump(t, const PlanHomeCard());
    expect(find.text('Fat Burn · Day 1'), findsOneWidget);
    expect(find.text('Cardio · 30 min'), findsOneWidget);

    await _tap(t, find.widgetWithText(FilledButton, 'Start'));
    expect(find.text('Review Workout'), findsOneWidget);
    await _tap(t, find.text('Save & Start'));
    expect(find.byType(AlertDialog), findsNothing);

    final saved = (await t.runAsync(db.routineDao.getAllRoutines))!.single;
    expect(
      (saved.name, saved.source, saved.planRunId, saved.planStep),
      ('Fat Burn · Day 1', 'plan', run, 0),
    );
    expect(saved.placeId, gym);
    expect(find.text('WORKOUT ${saved.id}'), findsOneWidget);
    final container = ProviderScope.containerOf(
      t.element(find.text('WORKOUT ${saved.id}')),
    );
    expect(
      await t.runAsync(() => container.read(myRoutinesProvider.future)),
      isEmpty,
    );
    await _tearDown(t);
  });

  testWidgets('a day already saved is reused, not rebuilt', (t) async {
    await _setUp(t);
    final id = await t.runAsync(() async {
      final run = await db.planDao.startRun('fat_burn');
      return db.routineDao.createRoutine(
        name: 'Fat Burn · Day 1',
        description: '',
        style: 'mixed',
        goal: '',
        level: 'beginner',
        equipment: 'None',
        estimatedMinutes: 30,
        source: 'plan',
        planRunId: run,
        planStep: 0,
      );
    });
    await _pump(t, const PlanHomeCard());
    await _tap(t, find.widgetWithText(FilledButton, 'Start'));
    expect(find.text('WORKOUT $id'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('finishing a workout moves the card on without a restart',
      (t) async {
    await _setUp(t);
    final run = (await t.runAsync(() => db.planDao.startRun('fat_burn')))!;
    await _pump(t, const PlanHomeCard());
    expect(find.text('Fat Burn · Day 1'), findsOneWidget);

    await t.runAsync(() async {
      final id = await db.routineDao.createRoutine(
        name: 'd',
        description: '',
        style: 'mixed',
        goal: '',
        level: 'beginner',
        equipment: 'None',
        estimatedMinutes: 30,
        source: 'plan',
        planRunId: run,
        planStep: 0,
      );
      await db.sessionDao.completeSession(
        await db.sessionDao.startSession(id),
      );
    });
    // What the workout screen does when a workout ends.
    ProviderScope.containerOf(t.element(find.byType(PlanHomeCard)))
        .invalidate(lastWorkoutProvider);
    await settle(t);
    expect(find.text('Fat Burn · Day 2'), findsOneWidget);
    await _tearDown(t);
  });

  for (final (name, screen, start) in [
    ('Home card', const PlanHomeCard() as Widget, 'Start'),
    ('plan page', const PlanDetailScreen(planKey: 'fat_burn'), 'Start Day 1'),
  ]) {
    testWidgets('the $name picks the place, and a day built elsewhere is not '
        'reused', (t) async {
      await _setUp(t);
      final (home, gym, atHome) = (await t.runAsync(() async {
        final home = await db.placeDao.createPlace('Home');
        final gym = await db.placeDao.createPlace('Gym');
        await db.placeDao.markUsed(home);
        final run = await db.planDao.startRun('fat_burn');
        final atHome = await db.routineDao.createRoutine(
          name: 'Fat Burn · Day 1',
          description: '',
          style: 'mixed',
          goal: '',
          level: 'beginner',
          equipment: 'None',
          estimatedMinutes: 30,
          source: 'plan',
          placeId: home,
          planRunId: run,
          planStep: 0,
        );
        return (home, gym, atHome);
      }))!;
      await _pump(t, screen);

      await _tap(t, find.widgetWithText(ChoiceChip, 'Gym'));
      await _tap(t, find.widgetWithText(FilledButton, start));
      expect(find.text('Review Workout'), findsOneWidget);
      await _tap(t, find.text('Save & Start'));
      final all = (await t.runAsync(db.routineDao.getAllRoutines))!;
      expect(all.singleWhere((r) => r.id != atHome).placeId, gym);
      expect(home, isNot(gym));
      await _tearDown(t);
    });
  }

  testWidgets('a run finished before plans had finals still counts',
      (t) async {
    await _setUp(t);
    await t.runAsync(() async {
      await _finishKickstart(5, finals: false);
      await db.planDao.startRun('kickstart');
    });
    await _pump(t, const PlanDetailScreen(planKey: 'kickstart'));
    expect(find.text('Beginner Kickstart · Lv 2'), findsOneWidget);
    await _tearDown(t);
  });

  for (final (logged, button, next) in [
    (5, 'Start Lv 2', 2),
    (3, 'Replay Lv 1', 1),
  ]) {
    testWidgets('a finished plan with $logged of 5 sets offers $button',
        (t) async {
      await _setUp(t);
      await t.runAsync(() async {
        await _finishKickstart(logged);
      });
      await _pump(t, const PlanDetailScreen(planKey: 'kickstart'));
      await _tap(t, find.widgetWithText(FilledButton, button));
      expect(find.text('Start Day 1'), findsOneWidget);
      expect(
        find.text('Beginner Kickstart · Lv 2'),
        next == 2 ? findsOneWidget : findsNothing,
      );

      // The level reaches the day that gets saved.
      await _tap(t, find.widgetWithText(FilledButton, 'Start Day 1'));
      await _tap(t, find.text('Save & Start'));
      final all = (await t.runAsync(db.routineDao.getAllRoutines))!;
      expect(
        all.last.name,
        next == 2
            ? 'Beginner Kickstart · Lv 2 · Day 1'
            : 'Beginner Kickstart · Day 1',
      );
      await _tearDown(t);
    });
  }

  testWidgets('a saved day the place can no longer do is rebuilt', (t) async {
    await _setUp(t);
    final old = await t.runAsync(() async {
      final home = await db.placeDao.createPlace('Home');
      final run = await db.planDao.startRun('fat_burn');
      final id = await db.routineDao.createRoutine(
        name: 'd',
        description: '',
        style: 'mixed',
        goal: '',
        level: 'beginner',
        equipment: 'Dumbbells',
        estimatedMinutes: 30,
        source: 'plan',
        placeId: home,
        planRunId: run,
        planStep: 0,
      );
      final carry = (await db.exerciseDao.getAllExercises())
          .firstWhere((e) => e.name == "Farmer's Carry");
      await db.routineDao.addExerciseToRoutine(
        routineId: id,
        exerciseId: carry.id,
        sortOrder: 0,
        sets: 3,
        durationSec: 30,
        restSec: 60,
      );
      return id;
    });
    await _pump(t, const PlanHomeCard());
    await _tap(t, find.widgetWithText(FilledButton, 'Start'));
    expect(find.text('WORKOUT $old'), findsNothing);
    expect(find.text('Review Workout'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('going back to a place reuses the day built there', (t) async {
    await _setUp(t);
    final atHome = await t.runAsync(() async {
      final home = await db.placeDao.createPlace('Home');
      final gym = await db.placeDao.createPlace('Gym');
      await db.placeDao.markUsed(gym);
      final run = await db.planDao.startRun('fat_burn');
      Future<int> day(int place) => db.routineDao.createRoutine(
        name: 'd',
        description: '',
        style: 'mixed',
        goal: '',
        level: 'beginner',
        equipment: 'None',
        estimatedMinutes: 30,
        source: 'plan',
        placeId: place,
        planRunId: run,
        planStep: 0,
      );
      final id = await day(home);
      await day(gym);
      return id;
    });
    await _pump(t, const PlanHomeCard());
    await _tap(t, find.widgetWithText(ChoiceChip, 'Home'));
    await _tap(t, find.widgetWithText(FilledButton, 'Start'));
    expect(find.text('WORKOUT $atHome'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('a ritual day opens as written, with no swap or regenerate',
      (t) async {
    await _setUp(t);
    await t.runAsync(() async {
      await db.placeDao.createPlace('Home');
      await db.planDao.startRun('warrior_monk');
    });
    await _pump(t, const PlanHomeCard());
    expect(find.text('Ritual · 30 min'), findsOneWidget);
    expect(find.byType(PlanPlacePicker), findsNothing);
    await _tap(t, find.widgetWithText(FilledButton, 'Start'));
    expect(find.text('Seated Breathing'), findsOneWidget);
    expect(find.byTooltip('Swap exercise'), findsNothing);
    expect(find.text('Regenerate'), findsNothing);
    await _tap(t, find.text('Save & Start'));

    final saved = (await t.runAsync(db.routineDao.getAllRoutines))!.single;
    expect(saved.planStep, 0);
    final names = await t.runAsync(() async {
      final byId = {
        for (final e in await db.exerciseDao.getAllExercises()) e.id: e.name,
      };
      return [
        for (final r in await db.routineDao.getRoutineExercises(saved.id))
          byId[r.exerciseId],
      ];
    });
    expect(names, [
      for (final m in planByKey('warrior_monk')!.steps.first.moves!) m.name,
    ]);
    await _tearDown(t);
  });

  testWidgets('removing every ritual move does not mention regenerate',
      (t) async {
    await _setUp(t);
    await t.runAsync(() => db.planDao.startRun('warrior_monk'));
    await _pump(t, const PlanHomeCard());
    await _tap(t, find.widgetWithText(FilledButton, 'Start'));
    for (var i = 0; i < 16; i++) {
      await _tap(t, find.byTooltip('Remove exercise').first);
    }
    expect(find.textContaining('regenerate'), findsNothing);
    expect(
      find.text('No exercises left. Go back and start the day again.'),
      findsOneWidget,
    );
    expect(
      t.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    await _tearDown(t);
  });

  for (final key in [null, 'removed_plan']) {
    testWidgets('with ${key ?? 'no plan'} the card offers the plans',
        (t) async {
      await _setUp(t);
      if (key != null) await t.runAsync(() => db.planDao.startRun(key));
      await _pump(t, const PlanHomeCard());
      expect(find.text('Plans'), findsOneWidget);
      await _tap(t, find.text('Plans'));
      expect(find.text('PLAN LIST'), findsOneWidget);
      await _tearDown(t);
    });
  }
}
