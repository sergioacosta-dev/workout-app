import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_exercises.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/stats_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/router.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';

/// (width, textScale) pairs every screen should lay out cleanly at.
const kScreenMatrix = [
  (360.0, 1.0),
  (400.0, 1.0),
  (430.0, 1.0),
  (360.0, 1.3),
  (400.0, 1.3),
];

/// (width, height, textScale) viewports for phones with real shell chrome.
const kShortScreenMatrix = [
  (360.0, 640.0, 1.0),
  (400.0, 700.0, 1.0),
  (360.0, 640.0, 1.3),
];

final testProfile = UserProfileTableData(
  id: 1,
  goal: 'Build muscle',
  why: '',
  level: 'Beginner',
  equipment: '',
  stylePref: 'mixed',
  timePref: '30 min',
  createdAt: DateTime(2026, 1, 1),
);

/// Registers every font family declared in pubspec.yaml (via the bundle's
/// FontManifest, so Barlow and MaterialIcons render for real instead of the
/// blocky test font).
Future<void> loadAppFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final family in manifest) {
    final loader = FontLoader(family['family'] as String);
    for (final font in family['fonts'] as List<dynamic>) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// In-memory db with exercises seeded and one completed session.
Future<AppDatabase> seededDb(WidgetTester t) async {
  late AppDatabase db;
  await t.runAsync(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedExercises(db);
    final rid = await db.routineDao.createRoutine(
      name: 'A fairly long routine name for narrow screens',
      description: 'd',
      style: 'weightlifting',
      goal: 'Build muscle',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 30,
    );
    final sid = await db.sessionDao.startSession(rid);
    await db.sessionDao.completeSession(sid);
  });
  return db;
}

final _shotKey = GlobalKey();

/// Writes build/screens/NAME.png from the currently pumped screen.
Future<void> shoot(WidgetTester t, String name) async {
  await t.runAsync(() async {
    final boundary =
        _shotKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('build/screens/$name.png');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
  });
}

/// Pumps [screen] in a themed app at [size]/[textScale], fails on any layout
/// exception, and optionally writes a PNG named [shot].
Future<void> pumpScreen(
  WidgetTester t,
  Widget screen, {
  required AppDatabase db,
  Size size = const Size(400, 800),
  double textScale = 1.0,
  String? shot,
  bool shell = false,
  StatsSnapshot? stats,
  String shellPath = '/screen',
  AppThemeId themeId = AppThemeId.hazard,
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  // shell: true wraps the screen in the real ScaffoldWithNav bottom bar.
  final router = shell
      ? GoRouter(
          initialLocation: shellPath,
          routes: [
            ShellRoute(
              builder: (_, _, child) => ScaffoldWithNav(child: child),
              routes: [GoRoute(path: shellPath, builder: (_, _) => screen)],
            ),
          ],
        )
      : GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => screen)]);
  await t.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          userProfileProvider.overrideWith((ref) => Stream.value(testProfile)),
          if (stats != null) statsProvider.overrideWith((ref) async => stats),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.of(themeId),
          routerConfig: router,
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      ),
    ),
  );
  await settle(t);
  expect(t.takeException(), isNull);
  if (shot != null) await shoot(t, shot);
}

/// Lets async providers resolve (drift streams need real time).
Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 5; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await t.pump(const Duration(milliseconds: 100));
  }
}
