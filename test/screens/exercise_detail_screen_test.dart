import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/screens/library/exercise_detail_screen.dart';
import 'package:workout_app/theme/app_theme.dart';

import '../support/screen_harness.dart';

Future<ExercisesTableData> byName(
  WidgetTester t,
  AppDatabase db,
  String name,
) async => (await t.runAsync(
  () => db.exerciseDao.getAllExercises(),
))!.firstWhere((e) => e.name == name);

Future<void> end(WidgetTester t, AppDatabase db) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(db.close);
}

const _safety =
    "Written guidance can't see your form. If something hurts, stop and "
    'ask a qualified person.';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('shows coaching, safety copy and Practice', (t) async {
    final db = await seededDb(t);
    final ex = await byName(t, db, 'Barbell Squat');
    await pumpScreen(
      t,
      ExerciseDetailScreen(exerciseId: ex.id),
      db: db,
      size: const Size(400, 3000),
    );
    for (final text in [
      _safety,
      'Setup',
      'Movement steps',
      'Breathing',
      'Key cues',
      'Common mistakes',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.byKey(const ValueKey('start-practice')), findsOneWidget);
    await end(t, db);
  });

  testWidgets('without coaching shows instructions and no Practice', (t) async {
    final db = await seededDb(t);
    final ex = await byName(t, db, 'Barbell Squat');
    await pumpScreen(
      t,
      ExerciseDetailScreen(exerciseId: ex.id, coaching: const {}),
      db: db,
    );
    expect(find.text(ex.instructions), findsOneWidget);
    expect(find.byKey(const ValueKey('start-practice')), findsNothing);
    await end(t, db);
  });

  testWidgets('unknown id says so', (t) async {
    final db = await seededDb(t);
    await pumpScreen(t, const ExerciseDetailScreen(exerciseId: -1), db: db);
    expect(find.text('Exercise not found.'), findsOneWidget);
    await end(t, db);
  });

  testWidgets('harder version and Practice push their routes', (t) async {
    final db = await seededDb(t);
    final ex = await byName(t, db, 'Push-Up');
    final harder = await byName(t, db, ex.progressesTo!);
    t.view.physicalSize = const Size(400, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(
      initialLocation: '/library/${ex.id}',
      routes: [
        GoRoute(
          path: '/library/:id',
          builder: (_, s) => ExerciseDetailScreen(
            exerciseId: int.parse(s.pathParameters['id']!),
          ),
        ),
        GoRoute(
          path: '/library/:id/practice',
          builder: (_, _) => const Scaffold(body: Text('practice stub')),
        ),
      ],
    );
    String location() =>
        router.routerDelegate.currentConfiguration.last.matchedLocation;
    await t.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
      ),
    );
    await settle(t);
    await t.tap(find.byKey(const ValueKey('start-practice')));
    await settle(t);
    expect(location(), '/library/${ex.id}/practice');
    router.pop();
    await settle(t);
    await t.tap(find.byKey(const ValueKey('harder-version')));
    await settle(t);
    expect(location(), '/library/${harder.id}');
    await end(t, db);
  });
}
