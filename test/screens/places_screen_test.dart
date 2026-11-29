import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/equipment_catalog.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/screens/onboarding/onboarding_screen.dart';
import 'package:workout_app/screens/places/place_editor_screen.dart';
import 'package:workout_app/screens/places/places_screen.dart';
import 'package:workout_app/theme/app_theme.dart';

import '../support/screen_harness.dart' show settle, testProfile;

late AppDatabase db;

Future<void> _open(WidgetTester t, {List<String> places = const ['Home']}) =>
    t.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      for (final name in places) {
        await db.placeDao.createPlace(name);
      }
    });

Future<void> _pump(WidgetTester t, {String at = '/places'}) async {
  t.view.physicalSize = const Size(400, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(
    initialLocation: at,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('HOME SCREEN')),
      GoRoute(path: '/start', builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const OnboardingScreen(editing: true),
      ),
      GoRoute(path: '/places', builder: (_, _) => const PlacesScreen()),
      GoRoute(
        path: '/places/:id',
        builder: (_, s) =>
            PlaceEditorScreen(placeId: int.parse(s.pathParameters['id']!)),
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
}

Future<void> _end(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero);
  await t.runAsync(db.close);
}

Future<List<PlacesTableData>> _places(WidgetTester t) async =>
    (await t.runAsync(db.placeDao.getPlaces))!;

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pump();
  await t.tap(finder);
  await settle(t);
}

Future<void> _enterName(WidgetTester t, String name, String action) async {
  await t.enterText(find.byType(TextField).last, name);
  await _tap(t, find.widgetWithText(FilledButton, action));
}

Finder _deleteButton(String name) => find.ancestor(
  of: find.byTooltip('Delete $name'),
  matching: find.byType(IconButton),
);

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('adding a place creates it and opens its equipment', (t) async {
    await _open(t);
    await _pump(t);
    await _tap(t, find.text('Add place'));
    await _enterName(t, ' Gym ', 'Add');
    expect((await _places(t)).map((p) => p.name), ['Home', 'Gym']);
    expect(find.byType(PlaceEditorScreen), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Gym'), findsOneWidget);
    await _end(t);
  });

  testWidgets('a duplicate name is refused with a message', (t) async {
    await _open(t);
    await _pump(t);
    await _tap(t, find.text('Add place'));
    await _enterName(t, 'home', 'Add');
    expect(
      find.text('You already have a place with that name'),
      findsOneWidget,
    );
    expect((await _places(t)).length, 1);
    await _end(t);
  });

  testWidgets('ticked equipment is saved to that place only', (t) async {
    await _open(t, places: ['Home', 'Gym']);
    await _pump(t);
    expect(find.text('Bodyweight only'), findsNWidgets(2));
    await _tap(t, find.text('Gym'));
    await _tap(t, find.widgetWithText(CheckboxListTile, 'Yoga Mat'));
    final places = await _places(t);
    expect(OwnedEquipment.decode(places[0].equipment).counts, isEmpty);
    expect(OwnedEquipment.decode(places[1].equipment).counts, {'Yoga Mat': 1});
    await _tap(t, find.byType(BackButton));
    expect(find.text('Yoga Mat'), findsOneWidget);
    await _end(t);
  });

  testWidgets('renaming updates the editor and the list', (t) async {
    await _open(t);
    await _pump(t);
    await _tap(t, find.text('Home'));
    await _tap(t, find.byTooltip('Rename'));
    await _enterName(t, 'Flat', 'Save');
    expect(find.widgetWithText(AppBar, 'Flat'), findsOneWidget);
    await _tap(t, find.byType(BackButton));
    expect(find.text('Flat'), findsOneWidget);
    await _end(t);
  });

  testWidgets('delete asks first', (t) async {
    await _open(t, places: ['Home', 'Gym']);
    await _pump(t);
    await _tap(t, _deleteButton('Gym'));
    expect(find.text('Delete Gym?'), findsOneWidget);
    await _tap(t, find.text('Cancel'));
    expect((await _places(t)).length, 2);
    await _tap(t, _deleteButton('Gym'));
    await _tap(t, find.text('Delete'));
    expect((await _places(t)).single.name, 'Home');
    expect(find.text('Gym'), findsNothing);
    await _end(t);
  });

  testWidgets('the only place cannot be deleted', (t) async {
    await _open(t);
    await _pump(t);
    expect(t.widget<IconButton>(_deleteButton('Home')).onPressed, isNull);
    await _end(t);
  });

  testWidgets('an unknown place id says so', (t) async {
    await _open(t);
    await _pump(t, at: '/places/999');
    expect(find.text('Place not found'), findsOneWidget);
    await _end(t);
  });

  testWidgets('finishing onboarding leaves exactly one Home', (t) async {
    await _open(t, places: []);
    await _pump(t, at: '/start');
    for (var i = 0; i < 5; i++) {
      await _tap(t, find.text('Next'));
    }
    await _tap(t, find.widgetWithText(CheckboxListTile, 'Yoga Mat'));
    await _tap(t, find.text('Get Started'));
    final home = (await _places(t)).single;
    expect(home.name, 'Home');
    expect(OwnedEquipment.decode(home.equipment).counts, {'Yoga Mat': 1});
    expect(find.text('HOME SCREEN'), findsOneWidget);
    await _end(t);
  });

  testWidgets('editing the profile has no equipment step', (t) async {
    await _open(t);
    await _pump(t, at: '/profile');
    expect(find.text('1 of 5'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await _tap(t, find.text('Next'));
    }
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('What equipment do you have?'), findsNothing);
    await _tap(t, find.text('Equipment'));
    expect(find.byType(PlacesScreen), findsOneWidget);
    await _end(t);
  });

  testWidgets('a long equipment list is cut to two lines', (t) async {
    await _open(t);
    await t.runAsync(() async {
      final home = (await db.placeDao.getPlaces()).single.id;
      await db.placeDao
          .updateEquipment(home, withFullGym(const OwnedEquipment()));
    });
    await _pump(t);
    final summary = t.widget<Text>(find.textContaining('Barbell,'));
    expect(summary.maxLines, 2);
    await _end(t);
  });
}
