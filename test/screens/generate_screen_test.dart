import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';
import 'package:workout_app/domain/stat_mapping.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/stats_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/screens/generate/generate_screen.dart';
import 'package:workout_app/screens/generate/review_workout_screen.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/domain/equipment_catalog.dart';
import 'package:workout_app/domain/owned_equipment.dart';

import '../support/screen_harness.dart' show settle;

late AppDatabase db;

UserProfileTableData _profile({String time = '30 min', String style = 'mixed'}) => UserProfileTableData(
      id: 1,
      goal: 'Build muscle',
      why: '',
      level: 'Beginner',
      equipment: '',
      stylePref: style,
      timePref: time,
      createdAt: DateTime(2026, 1, 1),
    );

Future<void> _setUp(WidgetTester t) async {
  await t.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
  });
}

Future<void> _tearDown(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero);
  await t.runAsync(db.close);
}

Future<void> _pumpApp(WidgetTester t, Widget home,
    {double scale = 1.0,
    UserProfileTableData? profile,
    StatsSnapshot? stats,
    String? reviewMarker,
    AppThemeId theme = AppThemeId.hazard,
    bool detailMarker = false}) async {
  t.view.physicalSize = const Size(320, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => home),
    if (reviewMarker != null)
      GoRoute(path: '/generate/review', builder: (_, _) => Text(reviewMarker)),
    if (detailMarker)
      GoRoute(
        path: '/library/:id',
        builder: (_, state) => Scaffold(
          appBar: AppBar(),
          body: Text('DETAIL ${state.pathParameters['id']}'),
        ),
      ),
  ]);
  await t.pumpWidget(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      userProfileProvider.overrideWith((ref) => Stream.value(profile)),
      if (stats != null) statsProvider.overrideWith((ref) async => stats),
    ],
    child: MaterialApp.router(
      theme: AppTheme.of(theme),
      routerConfig: router,
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
    ),
  ));
  await settle(t); // places come from a real drift stream
}

Future<void> _pumpGenerate(WidgetTester t,
        {double scale = 1.0, String time = '30 min'}) =>
    _pumpApp(t, const GenerateScreen(), scale: scale, profile: _profile(time: time));

bool _selected(WidgetTester t, String label) =>
    t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label)).selected;

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  for (final (id, radius) in [
    (AppThemeId.hazard, 0.0),
    (AppThemeId.blush, 999.0),
    (AppThemeId.minimal, 0.0),
  ]) {
    testWidgets('chips take their shape from the ${id.name} theme', (t) async {
      await _setUp(t);
      await _pumpApp(t, const GenerateScreen(),
          profile: _profile(time: '45 min'), theme: id);
      ChoiceChip chip(String l) =>
          t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, l));
      final shape = chip('45 min').shape! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(radius));
      final look = AppLook.of(id);
      if (id == AppThemeId.minimal) {
        expect(chip('45 min').selectedColor, look.accent);
        expect(chip('45 min').labelStyle?.color, look.onAccent);
        expect(chip('30 min').labelStyle?.color, isNot(look.onAccent));
      } else {
        expect(chip('45 min').selectedColor, look.accent.withValues(alpha: 0.2));
      }
      await _tearDown(t);
    });
  }

  testWidgets('duration chip is preselected from the profile', (t) async {
    await _setUp(t);
    await _pumpGenerate(t, time: '45 min');
    expect(find.text('New workout'), findsOneWidget);
    expect(_selected(t, '45 min'), isTrue);
    expect(_selected(t, '30 min'), isFalse);
    await _tearDown(t);
  });

  testWidgets('with no places, No equipment starts selected', (t) async {
    await _setUp(t);
    await _pumpGenerate(t);
    expect(_selected(t, 'No equipment'), isTrue);
    await _tearDown(t);
  });

  testWidgets('a weightlifting profile starts on Strength', (t) async {
    await _setUp(t);
    await _pumpApp(t, const GenerateScreen(),
        profile: _profile(style: 'Weightlifting'));
    expect(_selected(t, 'Strength'), isTrue);
    expect(_selected(t, 'For you'), isFalse);
    await _tearDown(t);
  });

  testWidgets('Upper body offers targets that can be combined', (t) async {
    await _setUp(t);
    await _pumpGenerate(t);
    expect(find.text('Target'), findsNothing);
    await t.tap(find.widgetWithText(ChoiceChip, 'Upper body'));
    await settle(t);
    expect(_selected(t, 'All'), isTrue);
    // No beginner bodyweight move for these, so they are not offered.
    expect(find.widgetWithText(ChoiceChip, 'Biceps'), findsNothing);
    await t.tap(find.widgetWithText(ChoiceChip, 'Chest'));
    await t.pump();
    await t.tap(find.widgetWithText(ChoiceChip, 'Back'));
    await t.pump();
    expect(_selected(t, 'Chest'), isTrue);
    expect(_selected(t, 'Back'), isTrue);
    expect(_selected(t, 'All'), isFalse);
    await t.tap(find.widgetWithText(ChoiceChip, 'Pull'));
    await t.pump();
    expect(_selected(t, 'Back'), isTrue);
    expect(_selected(t, 'Chest'), isFalse);
    await t.tap(find.widgetWithText(ChoiceChip, 'Lower body'));
    await settle(t);
    expect(_selected(t, 'All'), isTrue);
    expect(find.widgetWithText(ChoiceChip, 'Quads'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Pull'), findsNothing);
    await t.tap(find.widgetWithText(ChoiceChip, 'Core'));
    await t.pump();
    expect(find.text('Target'), findsNothing);
    await _tearDown(t);
  });

  testWidgets('Recovery offers the body spots and generates from one',
      (t) async {
    await _setUp(t);
    await _pumpApp(t, const GenerateScreen(),
        profile: _profile(), reviewMarker: 'REVIEW');
    await t.tap(find.widgetWithText(ChoiceChip, 'Recovery'));
    await settle(t);
    for (final spot in targetsFor(WorkoutType.recovery)) {
      expect(find.widgetWithText(ChoiceChip, spot.label), findsOneWidget);
    }
    expect(find.widgetWithText(ChoiceChip, 'Push'), findsNothing);
    await t.ensureVisible(find.widgetWithText(ChoiceChip, 'Hips'));
    await t.tap(find.widgetWithText(ChoiceChip, 'Hips'));
    await t.pump();
    await t.ensureVisible(find.text('Generate'));
    await t.tap(find.text('Generate'));
    await settle(t);
    expect(find.text('REVIEW'), findsOneWidget);
    expect(t.takeException(), isNull);
    await _tearDown(t);
  });

  testWidgets('unknown profile time falls back to 30 min', (t) async {
    await _setUp(t);
    await _pumpGenerate(t, time: 'whenever');
    expect(_selected(t, '30 min'), isTrue);
    await _tearDown(t);
  });

  testWidgets('choosing 45 min changes the block total to 10', (t) async {
    await _setUp(t);
    await _pumpGenerate(t);
    expect(find.text('7 exercises'), findsOneWidget);
    await t.tap(find.widgetWithText(ChoiceChip, '45 min'));
    await t.pump();
    expect(find.text('10 exercises'), findsOneWidget);
    expect(_selected(t, '45 min'), isTrue);
    await _tearDown(t);
  });

  testWidgets('picking a workout type changes the blocks and survives a '
      'duration change', (t) async {
    await _setUp(t);
    await _pumpGenerate(t);
    expect(_selected(t, 'For you'), isTrue);
    await t.tap(find.widgetWithText(ChoiceChip, 'Upper body'));
    await t.pump();
    await t.ensureVisible(find.widgetWithText(ChoiceChip, '45 min'));
    await t.tap(find.widgetWithText(ChoiceChip, '45 min'));
    await t.pump();
    expect(_selected(t, 'Upper body'), isTrue);
    expect(_selected(t, 'For you'), isFalse);
    await t.ensureVisible(find.text('Customize'));
    await t.tap(find.text('Customize'));
    await t.pumpAndSettle();
    expect(find.text('Cardio'), findsOneWidget); // the type chip, not a block
    await _tearDown(t);
  });

  testWidgets('tapping an exercise on review opens it, and back keeps the '
      'review', (t) async {
    await _setUp(t);
    final all = (await t.runAsync(() => db.exerciseDao.getAllExercises()))!;
    final draft = GenerateDraft(
      exercises: [
        for (final e in all.take(2))
          GeneratedExercise(
              exercise: e,
              role: SessionRole.strength,
              sets: 3,
              reps: 10,
              restSec: 60),
      ],
      formula: const SessionFormula([FormulaBlock(SessionRole.strength, 2)]),
      level: FitnessLevel.beginner,
      availableEquipment: const {},
    );
    await _pumpApp(t, ReviewWorkoutScreen(draft: draft), detailMarker: true);
    await t.tap(find.byTooltip('Remove exercise').last);
    await t.pump();
    expect(find.text(all[1].name), findsNothing);

    await t.tap(find.text(all[0].name));
    await t.pumpAndSettle();
    expect(find.text('DETAIL ${all[0].id}'), findsOneWidget);

    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text(all[0].name), findsOneWidget);
    expect(find.text(all[1].name), findsNothing);
    await _tearDown(t);
  });

  testWidgets('block editor is collapsed by default and expands', (t) async {
    await _setUp(t);
    await _pumpGenerate(t);
    expect(find.text('Customize'), findsOneWidget);
    expect(find.text('Add block'), findsNothing);
    await t.ensureVisible(find.text('Customize'));
    await t.tap(find.text('Customize'));
    await t.pumpAndSettle();
    expect(find.text('Add block'), findsOneWidget);
    await _tearDown(t);
  });

  testWidgets('generate stays disabled when the total is zero', (t) async {
    await _setUp(t);
    await _pumpGenerate(t);
    FilledButton gen() =>
        t.widget<FilledButton>(find.widgetWithText(FilledButton, 'Generate'));
    expect(gen().onPressed, isNotNull);
    await t.tap(find.text('Customize'));
    await t.pumpAndSettle();
    while (find.byTooltip('Remove block').evaluate().isNotEmpty) {
      final f = find.byTooltip('Remove block').first;
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pumpAndSettle();
    }
    expect(find.text('0 exercises'), findsOneWidget);
    expect(gen().onPressed, isNull);
    await _tearDown(t);
  });

  testWidgets('generate fits at 320 px and text scale 1.3', (t) async {
    await _setUp(t);
    await _pumpGenerate(t, scale: 1.3);
    await t.tap(find.text('Customize'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    await _tearDown(t);
  });

  testWidgets('review renders a 60-char exercise name at 320 px, scale 1.3',
      (t) async {
    await _setUp(t);
    final ex = (await t.runAsync(() => db.exerciseDao.getAllExercises()))!.first;
    final long = ex.copyWith(name: List.filled(60, 'W').join());
    final draft = GenerateDraft(
      exercises: [
        GeneratedExercise(
            exercise: long,
            role: SessionRole.strength,
            sets: 3,
            reps: 10,
            restSec: 60),
      ],
      formula: const SessionFormula([FormulaBlock(SessionRole.strength, 1)]),
      level: FitnessLevel.beginner,
      availableEquipment: const {},
    );
    await _pumpApp(t, ReviewWorkoutScreen(draft: draft), scale: 1.3);
    expect(find.text(long.name), findsOneWidget);
    expect(t.takeException(), isNull);
    await _tearDown(t);
  });

  for (final hasHistory in [false, true]) {
    testWidgets('generate still works with hasHistory=$hasHistory stats',
        (t) async {
      await _setUp(t);
      final snapshot = StatsSnapshot(
        stats: {for (final k in StatKind.values) k: hasHistory ? 10.0 : 0.0},
        weak: hasHistory ? StatKind.values : const [],
        level: 1,
        xp: 0,
        sessionCount: hasHistory ? 3 : 0,
        hasHistory: hasHistory,
      );
      await _pumpApp(t, const GenerateScreen(),
          profile: _profile(), stats: snapshot, reviewMarker: 'REVIEW');
      await t.runAsync(() async {
        await t.tap(find.widgetWithText(FilledButton, 'Generate'));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await t.pumpAndSettle();
      expect(find.text('REVIEW'), findsOneWidget);
      expect(t.takeException(), isNull);
      await _tearDown(t);
    });
  }

  group('places', () {
    late int home, gym;

    Future<void> setUpPlaces(WidgetTester t) async {
      await _setUp(t);
      await t.runAsync(() async {
        home = await db.placeDao.createPlace('Home');
        gym = await db.placeDao.createPlace('Gym');
        await db.placeDao.updateEquipment(
          gym,
          const OwnedEquipment(counts: {'Jump Rope': 1}),
        );
      });
    }

    Future<void> tap(WidgetTester t, Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await settle(t);
      await t.pumpAndSettle();
    }

    Finder chip(String name) => find.widgetWithText(ChoiceChip, name);
    // Chips scrolled far out of view are unloaded by the list.
    Future<void> pick(WidgetTester t, String name) async {
      await t.drag(find.byType(ListView).first, const Offset(0, 10000));
      await t.pumpAndSettle();
      await tap(t, chip(name));
    }

    testWidgets('No equipment drops the gear for this session only', (t) async {
      await setUpPlaces(t);
      await _pumpGenerate(t);
      await pick(t, 'Gym');
      await pick(t, 'No equipment');
      expect(_selected(t, 'No equipment'), isTrue);
      expect(_selected(t, 'Gym'), isFalse);
      await t.scrollUntilVisible(find.text('Bodyweight only'), 100,
          scrollable: find.byType(Scrollable).first);

      // Tapping the place again brings its gear back.
      await pick(t, 'Gym');
      expect(_selected(t, 'Gym'), isTrue);
      expect(_selected(t, 'No equipment'), isFalse);
      final saved = (await t.runAsync(() => db.placeDao.placeFor(gym)))!;
      expect(saved.equipment, contains('Jump Rope'));
      await _tearDown(t);
    });
    Future<PlacesTableData> place(WidgetTester t, int id) async =>
        (await t.runAsync(() => db.placeDao.placeFor(id)))!;

    testWidgets('the last used place is preselected', (t) async {
      await setUpPlaces(t);
      await t.runAsync(() => db.placeDao.markUsed(gym));
      await _pumpGenerate(t);
      expect(_selected(t, 'Gym'), isTrue);
      expect(_selected(t, 'Home'), isFalse);
      expect(find.text('Jump Rope'), findsOneWidget);
      expect(find.text('Manage places'), findsOneWidget);
      await _tearDown(t);
    });

    testWidgets('picking a place changes equipment, makes it current and keeps '
        'edited blocks', (t) async {
      await setUpPlaces(t);
      await _pumpGenerate(t);
      expect(find.text('Bodyweight only'), findsOneWidget);
      await tap(t, find.text('Customize'));
      await tap(t, find.byTooltip('More').first);
      expect(find.text('8 exercises'), findsOneWidget);
      await pick(t, 'Gym');
      expect(_selected(t, 'Gym'), isTrue);
      // Collapse the blocks so the equipment summary is on screen.
      await tap(t, find.text('Customize'));
      expect(find.text('Jump Rope'), findsOneWidget);
      expect(find.text('8 exercises'), findsOneWidget);
      final current = await t.runAsync(() => db.placeDao.placeFor(null));
      expect(current!.id, gym);
      await _tearDown(t);
    });

    testWidgets('a one-session tick is not saved and resets on switching',
        (t) async {
      await setUpPlaces(t);
      await _pumpGenerate(t);
      await tap(t, find.text('Equipment (this session only)'));
      final mat = find.widgetWithText(CheckboxListTile, 'Yoga Mat');
      await tap(t, mat);
      expect(t.widget<CheckboxListTile>(mat).value, isTrue);
      expect(
        OwnedEquipment.decode((await place(t, home)).equipment).counts,
        isEmpty,
      );
      await pick(t, 'Gym');
      await pick(t, 'Home');
      await t.ensureVisible(mat);
      expect(t.widget<CheckboxListTile>(mat).value, isFalse);
      await _tearDown(t);
    });

    testWidgets('equipment edited elsewhere shows up and keeps edited blocks',
        (t) async {
      await setUpPlaces(t);
      await _pumpGenerate(t);
      await tap(t, find.text('Customize'));
      await tap(t, find.byTooltip('More').first);
      await t.runAsync(
        () => db.placeDao.updateEquipment(
          home,
          const OwnedEquipment(counts: {'Yoga Mat': 1}),
        ),
      );
      await settle(t);
      expect(find.text('Yoga Mat'), findsOneWidget);
      expect(find.text('8 exercises'), findsOneWidget);
      await _tearDown(t);
    });

    testWidgets('saving from review stores the picked place', (t) async {
      await setUpPlaces(t);
      final ex =
          (await t.runAsync(() => db.exerciseDao.getAllExercises()))!.first;
      final draft = GenerateDraft(
        exercises: [
          GeneratedExercise(
              exercise: ex,
              role: SessionRole.strength,
              sets: 3,
              reps: 10,
              restSec: 60),
        ],
        formula: const SessionFormula([FormulaBlock(SessionRole.strength, 1)]),
        level: FitnessLevel.beginner,
        availableEquipment: const {},
        placeId: gym,
      );
      await _pumpApp(t, ReviewWorkoutScreen(draft: draft));
      await tap(t, find.text('Save for later'));
      await tap(t, find.widgetWithText(FilledButton, 'Save'));
      final routines = await t.runAsync(db.routineDao.getAllRoutines);
      expect(routines!.single.placeId, gym);
      await _tearDown(t);
    });
  
    testWidgets('a Full gym workout saves only the gear it uses', (t) async {
      await setUpPlaces(t);
      final bench = (await t.runAsync(() => db.exerciseDao.getAllExercises()))!
          .firstWhere((e) => e.name == 'Dumbbell Bench Press')
          .copyWith(equipment: 'dumbbells+bench');
      final draft = GenerateDraft(
        exercises: [
          GeneratedExercise(
              exercise: bench,
              role: SessionRole.strength,
              sets: 3,
              reps: 10,
              restSec: 60),
        ],
        formula: const SessionFormula([FormulaBlock(SessionRole.strength, 1)]),
        level: FitnessLevel.beginner,
        availableEquipment:
            withFullGym(const OwnedEquipment()).eligibilityCounts,
        placeId: gym,
      );
      await _pumpApp(t, ReviewWorkoutScreen(draft: draft));
      await tap(t, find.text('Save for later'));
      await tap(t, find.widgetWithText(FilledButton, 'Save'));
      final routines = await t.runAsync(db.routineDao.getAllRoutines);
      expect(routines!.single.equipment, 'Dumbbells, Bench');
      await _tearDown(t);
    });
  });
}
