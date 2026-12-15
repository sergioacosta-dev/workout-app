import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/router.dart';
import 'package:workout_app/screens/places/place_editor_screen.dart';
import 'package:workout_app/screens/profile/profile_screen.dart';
import 'package:workout_app/theme/app_theme.dart';

import '../support/screen_harness.dart' show settle;

late AppDatabase db;

Future<void> _open(WidgetTester t, {String why = 'General health'}) =>
    t.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.userProfileDao.saveProfile(
        goal: 'Stay active',
        why: why,
        level: 'Beginner',
        equipment: 'legacy',
        stylePref: 'Mixed',
        timePref: '30 min',
      );
      await db.placeDao.createPlace('Home');
    });

Future<void> _pump(
  WidgetTester t, {
  Size size = const Size(400, 900),
  double scale = 1,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const Text('SETTINGS PAGE')),
      GoRoute(
        path: '/places/:id',
        builder: (_, s) =>
            PlaceEditorScreen(placeId: int.parse(s.pathParameters['id']!)),
      ),
    ],
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp.router(
        theme: AppTheme.dark(),
        routerConfig: router,
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  );
  await settle(t);
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero);
  await t.runAsync(db.close);
}

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pump();
  await t.tap(finder);
  await settle(t);
}

Future<UserProfileTableData> _profile(WidgetTester t) async =>
    (await t.runAsync(db.userProfileDao.getProfile))!;

Finder _option(String value) => find.widgetWithText(ListTile, value);

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('shows the saved answers and locations', (t) async {
    await _open(t);
    await _pump(t);
    for (final text in [
      'Profile',
      'YOUR TRAINING',
      'Goal',
      'Why',
      'Level',
      'Style',
      'Session',
      'Stay active',
      'General health',
      'Beginner',
      'Mixed',
      '30 min',
      'WORKOUT LOCATIONS',
      'Home',
      'Add place',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await _end(t);
  });

  testWidgets('picking an option saves only that answer', (t) async {
    await _open(t);
    await _pump(t);
    final before = await _profile(t);
    await _tap(t, find.text('General health'));
    expect(find.text('Why are you working out?'), findsOneWidget);
    await _tap(t, _option('Aesthetic'));
    expect(find.text('Why are you working out?'), findsNothing);
    expect(find.text('Aesthetic'), findsOneWidget);
    expect(await _profile(t), before.copyWith(why: 'Aesthetic'));
    await _end(t);
  });

  testWidgets('dismissing the sheet saves nothing', (t) async {
    await _open(t);
    await _pump(t);
    final before = await _profile(t);
    await _tap(t, find.text('General health'));
    await t.tapAt(const Offset(10, 10));
    await settle(t);
    expect(find.text('Why are you working out?'), findsNothing);
    expect(await _profile(t), before);
    await _end(t);
  });

  testWidgets('the current answer is marked', (t) async {
    await _open(t);
    await _pump(t);
    await _tap(t, find.text('General health'));
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(
      find.descendant(
        of: _option('General health'),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    await _end(t);
  });

  testWidgets('a value outside the options still shows', (t) async {
    await _open(t, why: 'Old reason');
    await _pump(t);
    await _tap(t, find.text('Old reason'));
    expect(find.text('Why are you working out?'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNothing);
    await _end(t);
  });

  testWidgets('a failed save keeps the old answer', (t) async {
    await _open(t);
    await t.runAsync(
      () => db.customStatement(
        'CREATE TRIGGER no_update BEFORE UPDATE ON user_profile '
        "BEGIN SELECT RAISE(ABORT, 'no'); END",
      ),
    );
    await _pump(t);
    await _tap(t, find.text('General health'));
    await _tap(t, _option('Aesthetic'));
    expect(find.text('Could not save. Please try again.'), findsOneWidget);
    expect(find.text('General health'), findsOneWidget);
    expect((await _profile(t)).why, 'General health');
    await _end(t);
  });

  testWidgets('double tap on an option keeps the page open', (t) async {
    await _open(t);
    await _pump(t);
    await _tap(t, find.text('General health'));
    await t.tap(_option('Aesthetic'));
    await t.tap(_option('Aesthetic'), warnIfMissed: false);
    await settle(t);
    expect(t.takeException(), isNull);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('YOUR TRAINING'), findsOneWidget);
    expect((await _profile(t)).why, 'Aesthetic');
    await _end(t);
  });

  testWidgets('a load error shows a message, not a spinner', (t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          userProfileProvider.overrideWith((ref) => Stream.error('boom')),
        ],
        child: MaterialApp(theme: AppTheme.dark(), home: const ProfileScreen()),
      ),
    );
    await t.pump();
    await t.pump();
    expect(find.text('Could not load your profile.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    // Disposing the scope cancels Riverpod's pending retry timer.
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a location opens its editor', (t) async {
    await _open(t);
    await _pump(t);
    await _tap(t, find.text('Home'));
    expect(find.byType(PlaceEditorScreen), findsOneWidget);
    await _end(t);
  });

  testWidgets('small screen with large text scrolls', (t) async {
    await _open(t);
    await _pump(t, size: const Size(320, 568), scale: 2);
    expect(t.takeException(), isNull);
    await _tap(t, find.text('Stay active'));
    await _tap(t, _option('Improve flexibility'));
    expect(t.takeException(), isNull);
    expect((await _profile(t)).goal, 'Improve flexibility');
    await _end(t);
  });

  testWidgets('the app router sends /profile to the page', (t) async {
    await _open(t);
    late GoRouter router;
    await t.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: Consumer(
          builder: (_, ref, _) {
            router = ref.watch(routerProvider);
            return MaterialApp.router(
              theme: AppTheme.dark(),
              routerConfig: router,
            );
          },
        ),
      ),
    );
    await settle(t);
    router.go('/profile');
    await settle(t);
    expect(find.byType(ProfileScreen), findsOneWidget);
    await _end(t);
  });

  testWidgets('the Settings gear opens the settings page', (t) async {
    await _open(t);
    await _pump(t);
    await _tap(t, find.byTooltip('Settings'));
    expect(find.text('SETTINGS PAGE'), findsOneWidget);
    await _end(t);
  });
}
