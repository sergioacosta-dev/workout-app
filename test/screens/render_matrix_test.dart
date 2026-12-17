import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions, Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:workout_app/domain/about_info.dart' show kSafetyNote;
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/plans.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';
import 'package:workout_app/screens/generate/generate_screen.dart';
import 'package:workout_app/screens/generate/review_workout_screen.dart';
import 'package:workout_app/widgets/cyber_panel.dart';
import 'package:workout_app/widgets/routine_card.dart';
import 'package:workout_app/screens/history/history_screen.dart';
import 'package:workout_app/screens/stats/stats_screen.dart';
import 'package:workout_app/widgets/body_map.dart';
import 'package:workout_app/widgets/hazard_banner.dart';
import 'package:workout_app/domain/stat_mapping.dart';
import 'package:workout_app/providers/stats_provider.dart';
import 'package:workout_app/screens/home/home_screen.dart';
import 'package:workout_app/screens/plans/plan_detail_screen.dart';
import 'package:workout_app/screens/plans/plans_screen.dart';
import 'package:workout_app/screens/onboarding/onboarding_screen.dart';
import 'package:workout_app/domain/equipment_catalog.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/screens/assessment/assessment_rating_screen.dart';
import 'package:workout_app/domain/weight_units.dart';
import 'package:workout_app/widgets/equipment_picker.dart';
import 'package:workout_app/screens/places/place_editor_screen.dart';
import 'package:workout_app/screens/places/places_screen.dart';
import 'package:workout_app/screens/profile/profile_screen.dart';
import 'package:workout_app/screens/tools/tools_screen.dart';
import 'package:workout_app/screens/workout/active_workout_screen.dart';
import 'package:workout_app/screens/workout/session_summary_screen.dart';
import 'package:workout_app/widgets/rep_stepper.dart';
import 'package:workout_app/widgets/rest_view.dart';
import 'package:workout_app/widgets/set_dots.dart';
import 'package:workout_app/screens/library/library_screen.dart';
import 'package:workout_app/screens/library/practice_screen.dart';
import 'package:workout_app/data/coaching/coaching_library.dart';
import 'package:workout_app/screens/library/exercise_detail_screen.dart';

import 'package:workout_app/screens/settings/about_screen.dart';
import 'package:workout_app/screens/settings/settings_screen.dart';
import 'package:workout_app/theme/app_look.dart';

import '../support/screen_harness.dart';

const _longName = 'Seated hamstring stretch with towel!!'; // 40 chars

Future<void> done(WidgetTester t, AppDatabase db) async {
  await t.pumpWidget(const SizedBox());
  // Lets cancelled drift streams run their zero-duration cleanup timer.
  await t.pump(Duration.zero);
  await t.runAsync(db.close);
}

void main() {
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('harness writes a non-empty PNG for Home', (t) async {
    final db = await seededDb(t);
    await pumpScreen(t, const HomeScreen(), db: db, shot: 'home');
    expect(File('build/screens/home.png').lengthSync(), greaterThan(5000));
    await t.pumpWidget(const SizedBox());
    await t.runAsync(db.close);
  });

  group('Home, Generate, Review', () {
    final shortSizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    for (final (w, h, scale) in shortSizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      testWidgets('home with session and routine $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const HomeScreen(),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.byType(CyberPanel), findsWidgets);
        expect(t.takeException(), isNull);
        await shoot(t, 'home-full-$tag');
        // The list is lazy: scroll to each part before asserting it exists.
        await t.scrollUntilVisible(find.text('Repeat last'), 200);
        expect(find.text('Repeat last'), findsOneWidget);
        await t.scrollUntilVisible(find.byType(RoutineCard), 200);
        expect(find.byType(RoutineCard), findsOneWidget);
        expect(t.takeException(), isNull);
        await done(t, db);
      });

      testWidgets('home empty $tag', (t) async {
        late AppDatabase db;
        await t.runAsync(() async {
          db = AppDatabase.forTesting(NativeDatabase.memory());
        });
        await pumpScreen(t, const HomeScreen(),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.byType(RoutineCard), findsNothing);
        expect(find.textContaining('No saved routines'), findsOneWidget);
        expect(find.byType(CyberPanel), findsWidgets);
        expect(t.takeException(), isNull);
        await shoot(t, 'home-empty-$tag');
        await done(t, db);
      });

      testWidgets('generate $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const GenerateScreen(),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.widgetWithText(FilledButton, 'Generate'), findsOneWidget);
        expect(find.byType(CyberPanel), findsWidgets);
        await shoot(t, 'generate-$tag');
        // Below the fold on short screens: scroll it into view first.
        await t.scrollUntilVisible(find.text('Customize'), 100,
            scrollable: find.byType(Scrollable).first);
        await t.ensureVisible(find.text('Customize'));
        await t.pumpAndSettle();
        await t.tap(find.text('Customize'));
        await t.pumpAndSettle();
        expect(find.text('Add block'), findsOneWidget);
        await shoot(t, 'generate-blocks-$tag');
        await t.tap(find.text('Customize')); // collapse again
        await t.pumpAndSettle();
        await t.tap(find.text('Equipment (this session only)'));
        await t.pumpAndSettle();
        await settle(t);
        expect(find.text('Full gym'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'generate-equipment-$tag');
        await done(t, db);
      });

      testWidgets('plans $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const PlansScreen(),
            db: db, size: Size(w, h), textScale: scale, shot: 'plans-$tag');
        await done(t, db);
      });

      testWidgets('plan detail and Home card with an active plan $tag',
          (t) async {
        final db = await seededDb(t);
        await t.runAsync(() async {
          await db.placeDao.createPlace('Home');
          await db.placeDao.createPlace('Gym');
          await db.planDao.startRun('challenge30');
        });
        await pumpScreen(t, const PlanDetailScreen(planKey: 'challenge30'),
            db: db, size: Size(w, h), textScale: scale, shot: 'plan-$tag');
        expect(find.text('Start Day 1'), findsOneWidget);
        await pumpScreen(t, const HomeScreen(),
            db: db, size: Size(w, h), textScale: scale);
        await t.scrollUntilVisible(find.text('Up next'), 200,
            scrollable: find.byType(Scrollable).first);
        await t.ensureVisible(find.text('Manage places'));
        await settle(t);
        expect(t.takeException(), isNull);
        await shoot(t, 'home-plan-$tag');
        await done(t, db);
      });

      testWidgets('warrior monk days and Home card $tag', (t) async {
        final db = await seededDb(t);
        await t.runAsync(() => db.planDao.startRun('warrior_monk'));
        await pumpScreen(t, const PlanDetailScreen(planKey: 'warrior_monk'),
            db: db, size: Size(w, h), textScale: scale, shot: 'monk-$tag');
        expect(find.text('Start Day 1'), findsOneWidget);
        expect(find.text('Ritual · 30 min'), findsWidgets);
        expect(t.takeException(), isNull);
        await done(t, db);
      });

      testWidgets('warrior monk review $tag', (t) async {
        final db = await seededDb(t);
        final byName = await t.runAsync(() async => {
          for (final e in await db.exerciseDao.getAllExercises()) e.name: e,
        });
        final draft = GenerateDraft(
          exercises: [
            for (final m in planByKey('warrior_monk')!.steps.first.moves!)
              GeneratedExercise(
                exercise: byName![m.name]!,
                role: m.role,
                sets: m.sets,
                reps: m.reps,
                durationSec: m.seconds,
                restSec: m.restSec,
              ),
          ],
          formula: const SessionFormula([]),
          level: FitnessLevel.advanced,
          availableEquipment: const {},
          fixed: true,
        );
        await pumpScreen(t, ReviewWorkoutScreen(draft: draft),
            db: db, size: Size(w, h), textScale: scale,
            shot: 'monk-review-$tag');
        expect(t.takeException(), isNull);
        expect(find.text('Regenerate'), findsNothing);
        await done(t, db);
      });

      testWidgets('review $tag', (t) async {
        final db = await seededDb(t);
        late GenerateDraft draft;
        await t.runAsync(() async {
          final pool = await db.exerciseDao.getAllExercises();
          const formula = SessionFormula([
            FormulaBlock(SessionRole.warmup, 1),
            FormulaBlock(SessionRole.strength, 2),
            FormulaBlock(SessionRole.core, 1),
          ]);
          final fill = fillFormula(
            pool: pool,
            formula: formula,
            availableEquipment: const {},
            level: FitnessLevel.beginner,
          );
          draft = GenerateDraft(
            exercises: fill.exercises,
            formula: formula,
            level: FitnessLevel.beginner,
            availableEquipment: const {},
          );
        });
        await pumpScreen(t, ReviewWorkoutScreen(draft: draft),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.byTooltip('Swap exercise'), findsWidgets);
        expect(find.text('Save & Start'), findsOneWidget);
        // Rep-based rows show a range (target +/- 2), never a single number.
        expect(find.textContaining(RegExp(r'\d+ x \d+–\d+ reps')), findsWidgets);
        expect(find.byType(CyberPanel), findsWidgets);
        expect(t.takeException(), isNull);
        await shoot(t, 'review-$tag');
        await done(t, db);
      });
    }
  });

  group('Equipment picker and tap feedback', () {
    for (final (w, h, scale) in [(360.0, 800.0, 1.3), (360.0, 640.0, 1.3)]) {
      testWidgets('equipment selected + Full gym ${w}x${h}x$scale',
          (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const GenerateScreen(),
            db: db, size: Size(w, h), textScale: scale);
        // Below the fold on short screens: scroll it to the middle first.
        final section = find.text('Equipment (this session only)');
        await t.scrollUntilVisible(section, 100,
            scrollable: find.byType(Scrollable).first);
        await Scrollable.ensureVisible(t.element(section), alignment: 0.5);
        await t.pumpAndSettle();
        await t.tap(section);
        await t.pumpAndSettle();
        await settle(t);
        // Barbell: a plain quantity-stepper item (Dumbbells has its own UI).
        final first = find.widgetWithText(CheckboxListTile, 'Barbell');
        await Scrollable.ensureVisible(t.element(first), alignment: 0.5);
        await t.pumpAndSettle();
        await t.tap(first);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final full = find.text('Full gym');
        await Scrollable.ensureVisible(t.element(full), alignment: 0.5);
        await t.pumpAndSettle();
        await t.tap(full);
        await t.pumpAndSettle();
        await settle(t);
        expect(t.takeException(), isNull);
        await shoot(t, 'generate-equipment-selected-${w.toInt()}x${h.toInt()}x$scale');
        await done(t, db);
      });
    }

    testWidgets('Repeat last and routine card show ink and still tap',
        (t) async {
      final db = await seededDb(t);
      await pumpScreen(t, const HomeScreen(), db: db);
      for (final finder in [
        find.ancestor(
            of: find.text('Repeat last'), matching: find.byType(CyberPanel)),
        find.byType(RoutineCard),
      ]) {
        final panel = find.descendant(
            of: finder, matching: find.byType(CyberPanel)).evaluate().isEmpty
            ? finder
            : find.descendant(of: finder, matching: find.byType(CyberPanel));
        final ink = find.descendant(of: panel, matching: find.byType(InkWell));
        expect(ink, findsWidgets);
        // The InkWell's nearest Material is the panel's own, not a parent.
        final nearest = t.widget(
          find.ancestor(of: ink.first, matching: find.byType(Material)).first,
        );
        final inPanel = find
            .descendant(of: panel, matching: find.byType(Material))
            .evaluate()
            .map((e) => e.widget);
        expect(inPanel, contains(nearest));
        expect(t.widget<InkWell>(ink.first).onTap, isNotNull);
      }
      await done(t, db);
    });
  });

  group('Tools', () {
    // Task 3 fixes the Tools layout; entries that overflow today are skipped.
    // Key: '<state> <width>x<scale>'.
    const knownBroken = <String>{};

    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      Future<void> run(
        WidgetTester t,
        String state,
        Future<void> Function(WidgetTester) setup,
        void Function(WidgetTester) verify, {
        Future<void> Function(WidgetTester)? after,
      }) async {
        final db = await seededDb(t);
        await pumpScreen(
          t,
          const ToolsScreen(),
          db: db,
          size: Size(w, h),
          textScale: scale,
          shell: true,
        );
        await setup(t);
        await settle(t);
        expect(t.takeException(), isNull);
        verify(t);
        await shoot(t, 'tools-$state-$tag');
        if (after != null) await after(t);
        await t.pumpWidget(const SizedBox()); // disposes the drill Timer
        await t.runAsync(db.close);
      }

      bool skipFor(String s) => knownBroken.contains('$s $tag');

      testWidgets('drill idle $tag', (t) async {
        await run(t, 'drill-idle', (_) async {}, (_) {
          expect(find.text('Start'), findsOneWidget);
          expect(find.text('ROUNDS'), findsOneWidget);
        });
      }, skip: skipFor('drill-idle'));

      testWidgets('drill running $tag', (t) async {
        await run(
          t,
          'drill-running',
          (t) async {
            await t.tap(find.text('Start'));
            await t.pump(const Duration(seconds: 1));
          },
          (_) {
            expect(find.text('WORK'), findsOneWidget);
            expect(find.text('Pause'), findsOneWidget);
            expect(find.text('Start'), findsNothing);
          },
        );
      }, skip: skipFor('drill-running'));

      testWidgets('stretch six items $tag', (t) async {
        await run(
          t,
          'stretch-six',
          (t) async {
            await t.tap(find.text('Stretch Timer'));
            await t.pumpAndSettle();
            for (var i = 0; i < 6; i++) {
              await t.enterText(
                find.byType(TextField),
                i == 3 ? _longName : 'Stretch $i',
              );
              await t.tap(find.byIcon(Icons.add_circle));
              await t.pump();
            }
          },
          (t) {
            for (final n in [
              'Stretch 0',
              'Stretch 1',
              'Stretch 2',
              'Stretch 4',
              'Stretch 5',
            ]) {
              expect(find.text(n, skipOffstage: false), findsOneWidget);
            }
            expect(find.text(_longName, skipOffstage: false), findsOneWidget);
            expect(find.text('Start Sequence'), findsOneWidget);
          },
        );
      }, skip: skipFor('stretch-six'));

      Future<void> addStretches(WidgetTester t, {String? first}) async {
        await t.tap(find.text('Stretch Timer'));
        await t.pumpAndSettle();
        for (var i = 0; i < 3; i++) {
          await t.enterText(
            find.byType(TextField),
            i == 0 ? (first ?? 'Stretch 0') : 'Stretch $i',
          );
          await t.tap(find.byIcon(Icons.add_circle));
          await t.pump();
        }
      }

      testWidgets('drill done $tag', (t) async {
        await run(
          t,
          'drill-done',
          (t) async {
            await t.tap(find.text('Start'));
            await t.pump(const Duration(seconds: 700));
          },
          (_) {
            expect(find.text('DONE'), findsOneWidget);
            expect(find.text('Reset'), findsOneWidget);
          },
        );
      });

      testWidgets('stretch running long name $tag', (t) async {
        await run(
          t,
          'stretch-running',
          (t) async {
            await addStretches(t, first: _longName);
            await t.tap(find.text('Start Sequence'));
            await t.pump(const Duration(seconds: 1));
          },
          (_) {
            expect(find.text(_longName), findsOneWidget);
            expect(find.text('Stop'), findsOneWidget);
            expect(find.text('Start Sequence'), findsNothing);
          },
          after: (t) async {
            await t.tap(find.text('Stop'));
            await t.pump(const Duration(seconds: 2));
          },
        );
      });

      testWidgets('stretch keyboard open $tag', (t) async {
        await run(
          t,
          'stretch-keyboard',
          (t) async {
            await addStretches(t);
            t.view.viewInsets = const FakeViewPadding(bottom: 300);
            addTearDown(t.view.resetViewInsets);
            await t.tap(find.byType(TextField));
            await t.pump(const Duration(milliseconds: 300));
          },
          (t) {
            expect(FocusManager.instance.primaryFocus?.hasPrimaryFocus, isTrue);
            final field = t.getRect(find.byType(TextField));
            expect(field.bottom, lessThanOrEqualTo(h - 300));
            expect(find.byIcon(Icons.add_circle).hitTestable(), findsOneWidget);
          },
        );
      });
    }
  });

  group('Tools stretch start visibility', () {
    Future<AppDatabase> open(WidgetTester t) async {
      final db = await seededDb(t);
      await pumpScreen(
        t,
        const ToolsScreen(),
        db: db,
        size: const Size(360, 640),
        shell: true,
      );
      await t.tap(find.text('Stretch Timer'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'Stretch 0');
      await t.tap(find.byIcon(Icons.add_circle));
      await t.pump();
      return db;
    }

    Future<void> close(WidgetTester t, AppDatabase db) async {
      await t.pumpWidget(const SizedBox());
      await t.runAsync(db.close);
    }

    testWidgets('hidden while keyboard inset is up, back after', (t) async {
      final db = await open(t);
      addTearDown(t.view.resetViewInsets);
      await t.tap(find.byType(TextField));
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Start Sequence'), findsNothing);
      // Keyboard dismissed (e.g. Android back) but focus is still in place.
      t.view.viewInsets = FakeViewPadding.zero;
      await t.pump(const Duration(milliseconds: 300));
      expect(FocusManager.instance.primaryFocus?.hasPrimaryFocus, isTrue);
      expect(find.text('Start Sequence').hitTestable(), findsOneWidget);
      await close(t, db);
    });

    testWidgets('submitting an empty field unfocuses it', (t) async {
      final db = await open(t);
      await t.tap(find.byType(TextField));
      await t.pump();
      expect(
        t.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isTrue,
      );
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pump();
      expect(
        t.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isFalse,
      );
      await close(t, db);
    });
  });

  group('Workout, rest, summary', () {
    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];

    /// Db with a routine of [rows] (name, sets, reps, durationSec) and one
    /// earlier finished session of the first exercise, so "Last time" shows.
    Future<(AppDatabase, int)> workoutDb(
      WidgetTester t,
      List<(String, int, int?, int?)> rows,
    ) async {
      late AppDatabase db;
      late int rid;
      await t.runAsync(() async {
        db = AppDatabase.forTesting(NativeDatabase.memory());
        await seedExercises(db);
        final all = await db.exerciseDao.getAllExercises();
        int exId(String n) => all.firstWhere((e) => e.name == n).id;
        rid = await db.routineDao.createRoutine(
          name: 'Leg Day',
          description: '',
          style: 'weightlifting',
          goal: 'Build muscle',
          level: 'Beginner',
          equipment: 'None',
          estimatedMinutes: 30,
        );
        for (var i = 0; i < rows.length; i++) {
          final (name, sets, reps, dur) = rows[i];
          await db.routineDao.addExerciseToRoutine(
            routineId: rid,
            exerciseId: exId(name),
            sortOrder: i,
            sets: sets,
            reps: reps,
            durationSec: dur,
            restSec: 60,
          );
        }
        final sid = await db.sessionDao.startSession(rid);
        await db.sessionDao.logSet(
          sessionId: sid,
          exerciseId: exId(rows.first.$1),
          setNumber: 1,
          reps: 8,
          weightKg: 40,
        );
        await db.sessionDao.completeSession(sid);
      });
      return (db, rid);
    }

    const squat = 'Barbell Squat';
    const plank = 'Plank';

    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      for (final (label, equipment, exercise, expected) in [
        (
          'pair',
          '{"Dumbbells":{"4.54":2,"11.34":1,"15.88":1},"_unit":"lb"}',
          'Dumbbell Bench Press',
          'USE THE 10 lb PAIR',
        ),
        (
          'single',
          '{"Dumbbells":{"4.54":2,"11.34":1,"15.88":1},"_unit":"lb"}',
          'Dumbbell Row',
          'USE THE 10 lb',
        ),
        ('choose', '{"Dumbbells":2}', 'Dumbbell Row', 'Choose a weight'),
      ]) {
        testWidgets('dumbbell prompt $label $tag', (t) async {
          final (db, rid) = await workoutDb(t, [(exercise, 3, 10, null)]);
          await t.runAsync(() =>
              db.placeDao.saveHome(OwnedEquipment.decode(equipment)));
          await pumpScreen(t, ActiveWorkoutScreen(routineId: rid),
              db: db, size: Size(w, h), textScale: scale);
          await settle(t);
          expect(find.text(expected), findsOneWidget);
          expect(t.takeException(), isNull);
          await shoot(t, 'workout-dumbbell-$label-$tag');
          await done(t, db);
        });
      }

      testWidgets('workout mid-set $tag', (t) async {
        final (db, rid) = await workoutDb(t, [
          (squat, 3, 10, null),
          (plank, 1, null, 30),
        ]);
        await pumpScreen(t, ActiveWorkoutScreen(routineId: rid),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.byType(RepStepper), findsOneWidget);
        expect(find.byType(SetDots), findsOneWidget);
        expect(find.text('Last time'), findsOneWidget);
        expect(find.text('Done set 1'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'workout-reps-$tag');
        await done(t, db);
      });

      testWidgets('workout hold $tag', (t) async {
        final (db, rid) = await workoutDb(t, [
          (plank, 2, null, 30),
          (squat, 1, 10, null),
        ]);
        await pumpScreen(t, ActiveWorkoutScreen(routineId: rid),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.text('Hold for 30s'), findsOneWidget);
        expect(find.byType(RepStepper), findsNothing);
        expect(t.takeException(), isNull);
        await shoot(t, 'workout-hold-$tag');
        await done(t, db);
      });

      testWidgets('rest between sets $tag', (t) async {
        final (db, rid) = await workoutDb(t, [(squat, 3, 10, null)]);
        await pumpScreen(t, ActiveWorkoutScreen(routineId: rid),
            db: db, size: Size(w, h), textScale: scale);
        await t.tap(find.text('Done set 1'));
        await settle(t);
        expect(find.byType(RestView), findsOneWidget);
        expect(find.text('$squat · set 2'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'rest-sets-$tag');
        await done(t, db);
      });

      testWidgets('rest between exercises $tag', (t) async {
        final (db, rid) = await workoutDb(t, [
          (squat, 1, 10, null),
          (plank, 1, null, 30),
        ]);
        await pumpScreen(t, ActiveWorkoutScreen(routineId: rid),
            db: db, size: Size(w, h), textScale: scale);
        await t.tap(find.text('Done set 1'));
        await settle(t);
        expect(find.byType(RestView), findsOneWidget);
        expect(find.text('$plank · set 1'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'rest-exercises-$tag');
        await done(t, db);
      });

      testWidgets('summary $tag', (t) async {
        final (db, _) = await workoutDb(t, [(squat, 3, 10, null)]);
        await pumpScreen(t, const SessionSummaryScreen(sessionId: 1),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.text('Nice work'), findsOneWidget);
        expect(find.byKey(const Key('stat-sets')), findsOneWidget);
        expect(find.text('This month'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'summary-$tag');
        await done(t, db);
      });
    }
  });

  group('History, onboarding, profile', () {
    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      testWidgets('history with sessions $tag', (t) async {
        final db = await seededDb(t);
        await t.runAsync(() async {
          final rid = (await db.routineDao.getAllRoutines()).first.id;
          final sid = await db.sessionDao.startSession(rid);
          await db.sessionDao.completeSession(sid);
        });
        await pumpScreen(t, const HistoryScreen(),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.byType(CyberPanel), findsNWidgets(2));
        expect(t.takeException(), isNull);
        await shoot(t, 'history-$tag');
        await done(t, db);
      });

      testWidgets('history empty $tag', (t) async {
        late AppDatabase db;
        await t.runAsync(() async {
          db = AppDatabase.forTesting(NativeDatabase.memory());
        });
        await pumpScreen(t, const HistoryScreen(),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.textContaining('No workouts logged yet'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'history-empty-$tag');
        await done(t, db);
      });

      testWidgets('onboarding question step $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const OnboardingScreen(),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.text('What is your goal?'), findsOneWidget);
        expect(find.text('Stay active'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'onboarding-q-$tag');
        await done(t, db);
      });

      testWidgets('onboarding equipment step $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const OnboardingScreen(),
            db: db, size: Size(w, h), textScale: scale);
        for (var i = 0; i < 5; i++) {
          await t.tap(find.text('Next'));
          await t.pump();
        }
        await settle(t);
        expect(find.byType(EquipmentPicker), findsOneWidget);
        await t.tap(find.byType(CheckboxListTile).first);
        await settle(t);
        expect(find.text('Next'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'onboarding-equip-$tag');

        await t.tap(find.text('Next'));
        await settle(t);
        expect(find.text('Train safely'), findsOneWidget);
        expect(find.text(kSafetyNote), findsOneWidget);
        expect(find.text('Get Started'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'onboarding-safety-$tag');
        await done(t, db);
      });

      testWidgets('profile $tag', (t) async {
        final db = await seededDb(t);
        await t.runAsync(() async {
          await db.placeDao.saveHome(
              withFullGym(const OwnedEquipment()));
          await db.placeDao.createPlace(_longName.substring(0, 30));
        });
        await pumpScreen(t, const ProfileScreen(),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.text('YOUR TRAINING'), findsOneWidget);
        expect(find.text('Build muscle'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'profile-$tag');
        await t.tap(find.text('Goal'));
        await settle(t);
        expect(find.text('What is your goal?'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'profile-sheet-$tag');
        await done(t, db);
      });
    }
  });

  group('Stats and Home alert', () {
    const mixed = StatsSnapshot(
      stats: {
        StatKind.push: 72,
        StatKind.pull: 31,
        StatKind.legs: 58,
        StatKind.core: 45,
        StatKind.stam: 64,
        StatKind.flex: 22,
      },
      weak: [StatKind.flex, StatKind.pull],
      level: 7,
      xp: 0.64,
      sessionCount: 12,
      hasHistory: true,
    );
    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      testWidgets('stats mixed $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const StatsScreen(),
            db: db,
            stats: mixed,
            size: Size(w, h),
            textScale: scale,
            shell: true,
            shellPath: '/stats');
        expect(find.byType(BodyMap), findsOneWidget);
        expect(find.text('PULL'), findsOneWidget);
        expect(find.byType(HazardBanner), findsOneWidget);
        expect(t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
            3);
        expect(t.takeException(), isNull);
        await shoot(t, 'stats-mixed-$tag');
        await done(t, db);
      });

      testWidgets('stats empty $tag', (t) async {
        final db = await seededDb(t); // no logged sets
        await pumpScreen(t, const StatsScreen(),
            db: db,
            size: Size(w, h),
            textScale: scale,
            shell: true,
            shellPath: '/stats');
        expect(find.textContaining('Finish a session'), findsOneWidget);
        expect(find.byType(HazardBanner), findsNothing);
        expect(find.textContaining('NaN'), findsNothing);
        expect(t.takeException(), isNull);
        await shoot(t, 'stats-empty-$tag');
        await done(t, db);
      });

      testWidgets('home with imbalance alert $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const HomeScreen(),
            db: db, stats: mixed, size: Size(w, h), textScale: scale);
        expect(find.text('Flex and Pull are lagging'),
            findsOneWidget);
        expect(find.text('Repeat last'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'home-alert-$tag');
        await done(t, db);
      });
    }

    for (final (w, h, scale) in kShortScreenMatrix) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';
      testWidgets('stats sheet $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const StatsScreen(),
            db: db, stats: mixed, size: Size(w, h), textScale: scale);
        await t.tap(find.text('PULL'));
        await t.pumpAndSettle();
        await settle(t);
        expect(find.text('What trains PULL'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'stats-sheet-$tag');
        await done(t, db);
      });
    }
  });

  group('Equipment picker with dumbbell weights', () {
    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    Widget host(OwnedEquipment initial) => Scaffold(
      body: SingleChildScrollView(
        child: EquipmentPicker(initial: initial, onChanged: (_) {}),
      ),
    );
    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      testWidgets('picker owner inventory $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(
          t,
          host(OwnedEquipment(dumbbellsKg: {4.54: 2, 11.34: 1, 15.88: 1})),
          db: db,
          size: Size(w, h),
          textScale: scale,
        );
        expect(find.text('10 lb'), findsOneWidget);
        expect(find.text('35 lb'), findsOneWidget);
        expect(find.text('Add weight'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'picker-owner-$tag');
        await done(t, db);
      });

      testWidgets('picker legacy dumbbells $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(
          t,
          host(OwnedEquipment.decode('{"Dumbbells":2}')),
          db: db,
          size: Size(w, h),
          textScale: scale,
        );
        expect(find.text('Add your dumbbell weights'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'picker-legacy-$tag');
        await done(t, db);
      });

      testWidgets('picker full gym $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(
          t,
          host(withFullGym(OwnedEquipment(
            dumbbellsKg: {4.54: 2},
            unit: WeightUnit.kg,
          ))),
          db: db,
          size: Size(w, h),
          textScale: scale,
        );
        expect(find.text('Assisted Pull-up Machine'), findsOneWidget);
        expect(find.text('4.5 kg'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'picker-full-$tag');
        await done(t, db);
      });
    }
  });

  group('Assessment', () {
    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      for (final (label, attempt, text) in [
        ('fresh', null, 'Find your starting level'),
        ('offer', (1, 1), 'Try level 2'),
        ('easier', (3, 5), 'Try an easier level'),
      ]) {
        testWidgets('home card $label $tag', (t) async {
          final db = await seededDb(t);
          if (attempt != null) {
            await t.runAsync(() => db.assessmentDao
                .insertAttempt(level: attempt.$1, rating: attempt.$2, settled: false));
          }
          await pumpScreen(t, const HomeScreen(),
              db: db, size: Size(w, h), textScale: scale);
          expect(find.text(text), findsOneWidget);
          expect(t.takeException(), isNull);
          await shoot(t, 'assessment-card-$label-$tag');
          await done(t, db);
        });
      }

      testWidgets('rating screen $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const AssessmentRatingScreen(sessionId: 1, level: 2),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.text('Barely finished'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'assessment-rate-$tag');
        await done(t, db);
      });

      for (final (label, button, expected) in [
        ('settled', 'Just right', 'Your level: 2'),
        ('next', 'Too easy', 'Next: Level 3'),
        ('easier', 'Barely finished', 'Next: an easier workout'),
      ]) {
        testWidgets('rating result $label $tag', (t) async {
          final db = await seededDb(t);
          await pumpScreen(t, const AssessmentRatingScreen(sessionId: 1, level: 2),
              db: db, size: Size(w, h), textScale: scale);
          await t.ensureVisible(find.text(button));
          await t.tap(find.text(button));
          await settle(t);
          expect(find.text(expected), findsOneWidget);
          expect(t.takeException(), isNull);
          await shoot(t, 'assessment-result-$label-$tag');
          await done(t, db);
        });
      }

      testWidgets('stats retake button $tag', (t) async {
        final db = await seededDb(t);
        const seeded = StatsSnapshot(
          stats: {
            StatKind.push: 35,
            StatKind.pull: 35,
            StatKind.legs: 35,
            StatKind.core: 35,
            StatKind.stam: 35,
            StatKind.flex: 35,
          },
          weak: [],
          level: 1,
          xp: 0.2,
          sessionCount: 1,
          hasHistory: false,
          assessedLevel: 3,
        );
        await pumpScreen(t, const StatsScreen(),
            db: db, size: Size(w, h), textScale: scale, stats: seeded);
        await t.ensureVisible(find.byKey(const ValueKey('retake-level')));
        expect(find.text('Retake starting level'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'assessment-retake-$tag');
        await done(t, db);
      });
    }
  });

  group('Library', () {
    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';
      testWidgets('library tab $tag', (t) async {
        final db = await seededDb(t);
        await pumpScreen(t, const LibraryScreen(),
            db: db,
            size: Size(w, h),
            textScale: scale,
            shell: true,
            shellPath: '/library',
            shot: 'library-$tag');
        expect(find.text('Only what I can do'), findsOneWidget);
        await done(t, db);
      });

      testWidgets('exercise page $tag', (t) async {
        final db = await seededDb(t);
        final id = (await t.runAsync(() => db.exerciseDao.getAllExercises()))!
            .firstWhere((e) => e.name == 'Barbell Squat')
            .id;
        await pumpScreen(t, ExerciseDetailScreen(exerciseId: id),
            db: db, size: Size(w, h), textScale: scale, shot: 'exercise-$tag');
        expect(find.byKey(const ValueKey('start-practice')), findsOneWidget);
        await done(t, db);
      });

      testWidgets('practice stages $tag', (t) async {
        final db = await seededDb(t);
        // The sample with the most self-check text.
        int length(String name) => kCoaching[name]!.mistakes
            .fold(0, (n, m) => n + m.question.length + m.fix.length);
        final longest = kCoaching.keys
            .reduce((a, b) => length(a) >= length(b) ? a : b);
        final id = (await t.runAsync(() => db.exerciseDao.getAllExercises()))!
            .firstWhere((e) => e.name == longest)
            .id;
        await pumpScreen(t, PracticeScreen(exerciseId: id),
            db: db,
            size: Size(w, h),
            textScale: scale,
            shot: 'practice-setup-$tag');
        await t.tap(find.text('Start'));
        await t.pump(const Duration(seconds: 6));
        expect(t.takeException(), isNull);
        await shoot(t, 'practice-run-$tag');
        await t.tap(find.text('End early'));
        await t.pump();
        for (var i = 0; i < kCoaching[longest]!.mistakes.length; i++) {
          final no = find.byKey(ValueKey('check-$i-no'));
          await t.scrollUntilVisible(no, 100,
              scrollable: find.byType(Scrollable).last);
          // Built is not the same as on screen: bring it above the buttons.
          await t.ensureVisible(no);
          await t.pump();
          await t.tap(no);
          await t.pump();
        }
        expect(t.takeException(), isNull);
        // Still on the self-check: no tap strayed onto the buttons below.
        expect(find.text('Practice again'), findsOneWidget);
        await shoot(t, 'practice-check-$tag');
        await done(t, db);
      });
    }
  });

  group('Places', () {
    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    // 30 characters with wide letters: the longest name allowed.
    const longName = 'WWWWWWWW Downtown Fitness Club';

    Future<(AppDatabase, int)> placesDb(WidgetTester t) async {
      final db = await seededDb(t);
      final id = (await t.runAsync(() async {
        await db.placeDao.createPlace('Home');
        await db.placeDao.createPlace('Gym');
        await db.placeDao.createPlace('Park');
        final id = await db.placeDao.createPlace(longName);
        await db.placeDao.updateEquipment(
          id,
          const OwnedEquipment(
            counts: {'Barbell': 1, 'Pull-up Bar': 1, 'Yoga Mat': 1},
          ),
        );
        await db.placeDao.markUsed(id);
        return id;
      }))!;
      return (db, id);
    }

    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      testWidgets('places list $tag', (t) async {
        final (db, _) = await placesDb(t);
        await pumpScreen(t, const PlacesScreen(),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.text(longName), findsOneWidget);
        await shoot(t, 'places-$tag');
        await t.scrollUntilVisible(find.text('Add place'), 200);
        expect(t.takeException(), isNull);
        await done(t, db);
      });

      testWidgets('place editor $tag', (t) async {
        final (db, id) = await placesDb(t);
        await pumpScreen(t, PlaceEditorScreen(placeId: id),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.byType(EquipmentPicker), findsOneWidget);
        expect(find.byTooltip('Rename'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'place-editor-$tag');
        await done(t, db);
      });

      testWidgets('generate with four places $tag', (t) async {
        final (db, _) = await placesDb(t);
        await pumpScreen(t, const GenerateScreen(),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.widgetWithText(ChoiceChip, longName), findsOneWidget);
        expect(find.text('Manage places'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'generate-places-$tag');
        await t.scrollUntilVisible(
          find.widgetWithText(FilledButton, 'Generate'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(t.takeException(), isNull);
        await done(t, db);
      });
    }
  });

  group('Gym equipment', () {
    final sizes = [
      for (final (w, scale) in kScreenMatrix) (w, 800.0, scale),
      ...kShortScreenMatrix,
    ];
    for (final (w, h, scale) in sizes) {
      final tag = '${w.toInt()}x${h.toInt()}x$scale';

      testWidgets('exercise needing three items $tag', (t) async {
        final db = await seededDb(t);
        final id = (await t.runAsync(() => db.exerciseDao.getAllExercises()))!
            .firstWhere((e) => e.name == 'Barbell Bench Press')
            .id;
        await pumpScreen(t, ExerciseDetailScreen(exerciseId: id),
            db: db, size: Size(w, h), textScale: scale);
        expect(find.text('Needs: barbell, bench, squat rack'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'detail-three-needs-$tag');
        await done(t, db);
      });

      testWidgets('home card with a long gear list $tag', (t) async {
        final db = await seededDb(t);
        await t.runAsync(() => db.routineDao.createRoutine(
              name: 'Gym day',
              description: '',
              style: 'mixed',
              goal: '',
              level: 'beginner',
              equipment: equipmentSummary([
                'barbell+bench+squat rack',
                'dumbbells+incline bench',
                'cable machine',
                'lat pulldown machine',
              ]),
              estimatedMinutes: 30,
            ));
        await pumpScreen(t, const HomeScreen(),
            db: db, size: Size(w, h), textScale: scale);
        await t.scrollUntilVisible(find.text('Gym day'), 200);
        await settle(t);
        expect(find.textContaining('Dumbbells, Barbell'), findsOneWidget);
        expect(t.takeException(), isNull);
        await shoot(t, 'home-gym-card-$tag');
        await done(t, db);
      });
    }
  });

  group('key screens in every theme', () {
    final screens = <String, Widget>{
      'generate': const GenerateScreen(),
      'home': const HomeScreen(),
      'profile': const ProfileScreen(),
      'settings': const SettingsScreen(),
      'about': const AboutScreen(),
    };
    for (final id in [AppThemeId.blush, AppThemeId.minimal]) {
      for (final (w, h, scale) in [(320.0, 640.0, 1.3), (400.0, 800.0, 1.0)]) {
        screens.forEach((name, screen) {
          testWidgets('$name in ${id.name} at ${w.toInt()}x${h.toInt()}x$scale',
              (t) async {
            final db = await seededDb(t);
            await pumpScreen(t, screen,
                db: db,
                size: Size(w, h),
                textScale: scale,
                themeId: id,
                shot: '${id.name}-$name-${w.toInt()}');
            await done(t, db);
          });
        });
      }
    }
  });

  group('stats panels in every theme', () {
    Future<void> addHistory(WidgetTester t, AppDatabase db) =>
        t.runAsync(() async {
          final all = await db.exerciseDao.getAllExercises();
          final routine = (await db.routineDao.getAllRoutines()).first.id;
          for (var week = 0; week < 10; week++) {
            final sid = await db.sessionDao.startSession(routine);
            for (var i = 0; i < 8; i++) {
              await db.sessionDao.logSet(
                sessionId: sid,
                exerciseId: all[i * 11].id,
                setNumber: 1,
                reps: 8 + i + (10 - week),
                weightKg: i.isEven ? 10.0 + 9 - week : null,
                holdSec: all[i * 11].isHold ? 40 : null,
              );
            }
            await db.sessionDao.completeSession(sid);
            final at = DateTime.now().subtract(Duration(days: week * 7 + 1));
            await (db.update(db.workoutSessionsTable)
                  ..where((r) => r.id.equals(sid)))
                .write(WorkoutSessionsTableCompanion(completedAt: Value(at)));
          }
        });

    for (final id in AppThemeId.values) {
      for (final (w, h, scale) in [(320.0, 640.0, 1.3), (400.0, 800.0, 1.0)]) {
        for (final panel in ['status', 'radar', 'telemetry', 'log']) {
          for (final filled in [true, false]) {
            final tag = '${id.name}-$panel-${w.toInt()}'
                '${filled ? '' : '-empty'}';
            testWidgets('stats $tag', (t) async {
              final db = await seededDb(t);
              if (filled) await addHistory(t, db);
              await pumpScreen(t, const StatsScreen(),
                  db: db, size: Size(w, h), textScale: scale, themeId: id);
              await t.tap(find.byKey(ValueKey('panel-$panel')));
              await settle(t);
              expect(t.takeException(), isNull);
              await shoot(t, 'stats-$tag');
              // The rest of the panel, below the fold.
              await t.drag(
                  find.byType(Scrollable).last, const Offset(0, -600),
                  warnIfMissed: false);
              await settle(t);
              expect(t.takeException(), isNull);
              await shoot(t, 'stats-$tag-lower');
              await done(t, db);
            });
          }
        }
      }
    }
  });
}
