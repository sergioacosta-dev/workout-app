import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/stat_mapping.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/stats_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/screens/stats/stats_screen.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/body_map.dart';
import 'package:workout_app/widgets/hazard_banner.dart';

import '../support/screen_harness.dart';

/// Mockup data: pull and flex weak, flex the weakest.
const pullWeak = StatsSnapshot(
  stats: {
    StatKind.push: 72,
    StatKind.pull: 31.4,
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

const _labels = ['PUSH', 'PULL', 'LEGS', 'CORE', 'STAM', 'FLEX'];

Future<void> _close(WidgetTester t, AppDatabase db) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(db.close);
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('pull-weak history shows stats, level and imbalance', (t) async {
    final db = await seededDb(t);
    await pumpScreen(t, const StatsScreen(), db: db, stats: pullWeak);
    for (final l in _labels) {
      expect(find.text(l), findsOneWidget);
    }
    expect(find.text('31'), findsOneWidget); // 31.4 rounds to 31
    expect(find.text('07'), findsOneWidget);
    expect(find.text('OPERATOR'), findsOneWidget);
    expect(find.byType(BodyMap), findsOneWidget);
    final banner = find.byType(HazardBanner);
    expect(banner, findsOneWidget);
    expect(
      find.descendant(
        of: banner,
        matching: find.textContaining(
          'Flex 22 and Pull 31 are lagging. Train mobility and pull to bring them up.',
          findRichText: true,
        ),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('12 sessions'), findsOneWidget);
    await _close(t, db);
  });

  testWidgets('empty history shows the no-data state, no banner, no NaN',
      (t) async {
    final db = await seededDb(t); // one session, no logged sets
    await pumpScreen(t, const StatsScreen(), db: db);
    expect(find.textContaining('Finish a session to power up'), findsOneWidget);
    expect(find.byType(HazardBanner), findsNothing);
    expect(find.textContaining('NaN'), findsNothing);
    expect(find.text('0'), findsNWidgets(6));
    expect(find.byType(BodyMap), findsOneWidget);
    await _close(t, db);
  });

  testWidgets('a starting level without history shows the stats, not no-data',
      (t) async {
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
    final db = await seededDb(t);
    await pumpScreen(t, const StatsScreen(), db: db, stats: seeded);
    expect(find.textContaining('Finish a session to power up'), findsNothing);
    expect(find.text('35'), findsNWidgets(6));
    expect(find.byType(HazardBanner), findsNothing);
    await _close(t, db);
  });

  testWidgets('tapping a stat row lists exercises that train it', (t) async {
    final db = await seededDb(t);
    late String top;
    await t.runAsync(() async {
      final all = await db.exerciseDao.getAllExercises();
      double w(ExercisesTableData e) => statWeights(e)[StatKind.pull] ?? 0;
      all.sort((a, b) => w(b) != w(a)
          ? w(b).compareTo(w(a))
          : a.name.compareTo(b.name));
      top = all.first.name;
    });
    await pumpScreen(t, const StatsScreen(),
        db: db, stats: pullWeak, size: const Size(360, 640), textScale: 1.3);
    await t.tap(find.text('PULL'));
    await t.pumpAndSettle();
    await settle(t);
    expect(find.text('What trains PULL'), findsOneWidget);
    expect(find.text(top), findsOneWidget);
    expect(t.takeException(), isNull);
    await _close(t, db);
  });

  testWidgets('tapping the hip ring on the map opens FLEX', (t) async {
    final db = await seededDb(t);
    await pumpScreen(t, const StatsScreen(), db: db, stats: pullWeak);
    final r = t.getRect(find.byType(BodyMap));
    await t.tapAt(r.center); // hip ring sits at the figure's center
    await t.pumpAndSettle();
    await settle(t);
    expect(find.text('What trains FLEX'), findsOneWidget);
    await _close(t, db);
  });

  testWidgets('error state offers a retry that reloads', (t) async {
    final db = await seededDb(t);
    var calls = 0;
    await t.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        userProfileProvider.overrideWith((ref) => Stream.value(testProfile)),
        statsProvider.overrideWith((ref) async {
          calls++;
          throw StateError('boom');
        }),
      ],
      child: MaterialApp(theme: AppTheme.dark(), home: const StatsScreen()),
    ));
    await settle(t);
    expect(find.textContaining('Could not load stats'), findsOneWidget);
    final before = calls;
    await t.tap(find.text('Retry'));
    await settle(t);
    expect(calls, greaterThan(before));
    await _close(t, db);
  });
}
