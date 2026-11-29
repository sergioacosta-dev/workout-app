import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/router.dart';
import 'package:workout_app/screens/library/library_screen.dart';
import 'package:workout_app/theme/app_theme.dart';

import '../support/screen_harness.dart';

Future<void> search(WidgetTester t, String text) async {
  await t.enterText(find.byKey(const ValueKey('library-search')), text);
  await t.pump();
}

bool onlyMine(WidgetTester t) => t
    .widget<SwitchListTile>(find.byKey(const ValueKey('library-only-mine')))
    .value;

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('starts filtered to what the user can do', (t) async {
    final db = await seededDb(t);
    await pumpScreen(t, const LibraryScreen(), db: db);
    expect(onlyMine(t), isTrue);
    await search(t, 'push-up');
    expect(find.text('Push-Up'), findsOneWidget);
    await search(t, 'barbell squat');
    expect(find.text('Barbell Squat'), findsNothing);
    await t.tap(find.byKey(const ValueKey('library-only-mine')));
    await t.pump();
    expect(find.text('Barbell Squat'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(Duration.zero); // drift stream cleanup timer
    await t.runAsync(db.close);
  });

  testWidgets('clear filters empties search, dropdowns and the switch', (
    t,
  ) async {
    final db = await seededDb(t);
    await pumpScreen(t, const LibraryScreen(), db: db);
    await t.tap(find.byKey(const ValueKey('library-type')));
    await t.pumpAndSettle();
    await t.tap(find.text('mobility').last);
    await t.pumpAndSettle();
    await search(t, 'zzz');
    expect(find.text('No exercises match.'), findsOneWidget);
    await t.tap(find.text('Clear filters'));
    await t.pump();
    expect(find.text('No exercises match.'), findsNothing);
    expect(onlyMine(t), isFalse);
    expect(find.text('All types'), findsOneWidget);
    expect(find.text('All muscles'), findsOneWidget);
    expect(
      t
          .widget<TextField>(find.byKey(const ValueKey('library-search')))
          .controller!
          .text,
      isEmpty,
    );
    await t.pumpWidget(const SizedBox());
    await t.pump(Duration.zero); // drift stream cleanup timer
    await t.runAsync(db.close);
  });

  testWidgets('Library is the fifth tab', (t) async {
    final db = await seededDb(t);
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(
      routes: [
        ShellRoute(
          builder: (_, _, child) => ScaffoldWithNav(child: child),
          routes: [
            GoRoute(path: '/', builder: (_, _) => const Text('home')),
            GoRoute(path: '/library', builder: (_, _) => const LibraryScreen()),
          ],
        ),
      ],
    );
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          userProfileProvider.overrideWith((ref) => Stream.value(testProfile)),
        ],
        child: MaterialApp.router(theme: AppTheme.dark(), routerConfig: router),
      ),
    );
    await settle(t);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    await t.tap(find.text('Library'));
    await settle(t);
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      '/library',
    );
    expect(
      t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      4,
    );
    await t.pumpWidget(const SizedBox());
    await t.pump(Duration.zero); // drift stream cleanup timer
    await t.runAsync(db.close);
  });

  testWidgets('the filter follows the current place and names it', (t) async {
    final db = await seededDb(t);
    late int gym;
    await t.runAsync(() async {
      await db.placeDao.createPlace('Home');
      gym = await db.placeDao.createPlace('Gym');
      await db.placeDao.updateEquipment(
        gym,
        const OwnedEquipment(counts: {'Barbell': 1, 'Squat Rack': 1}),
      );
    });
    await pumpScreen(t, const LibraryScreen(), db: db);
    expect(find.text('Showing: Home'), findsOneWidget);
    await search(t, 'barbell squat');
    expect(find.text('Barbell Squat'), findsNothing);
    await t.runAsync(() => db.placeDao.markUsed(gym));
    await settle(t);
    expect(find.text('Showing: Gym'), findsOneWidget);
    expect(find.text('Barbell Squat'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('library-only-mine')));
    await t.pump();
    expect(find.textContaining('Showing:'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(Duration.zero);
    await t.runAsync(db.close);
  });
}
