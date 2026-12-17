import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/providers/database_provider.dart';
import 'package:workout_app/providers/history_provider.dart';
import 'package:workout_app/providers/user_profile_provider.dart';
import 'package:workout_app/screens/stats/stats_screen.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/charts/radar_chart.dart';

import '../support/screen_harness.dart';
import 'stats_screen_test.dart' show pullWeak;

Future<void> _open(WidgetTester t, String panel) async {
  await t.tap(find.byKey(ValueKey('panel-$panel')));
  await settle(t);
}

Future<void> _close(WidgetTester t, AppDatabase db) async {
  await t.pumpWidget(const SizedBox());
  await t.runAsync(db.close);
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('opens on Status, Radar replaces it', (t) async {
    final db = await seededDb(t);
    await pumpScreen(t, const StatsScreen(), db: db, stats: pullWeak);
    expect(find.text('OPERATOR'), findsOneWidget);
    expect(find.byType(RadarChart), findsNothing);
    await _open(t, 'radar');
    expect(find.byType(RadarChart), findsOneWidget);
    expect(find.text('Start session'), findsNothing);
    await _close(t, db);
  });

  testWidgets('the weakest stat starts selected; tapping selects another',
      (t) async {
    final db = await seededDb(t);
    await pumpScreen(t, const StatsScreen(), db: db, stats: pullWeak);
    await _open(t, 'radar');
    expect(find.textContaining('FLEX 0, this week'), findsOneWidget);
    await t.tap(find.text('PULL'));
    await settle(t);
    expect(find.textContaining('PULL 0, this week'), findsOneWidget);
    final box = t.getRect(find.byKey(const ValueKey('line-plot')));
    await t.ensureVisible(find.byKey(const ValueKey('line-plot')));
    await t.pump();
    final plot = t.getRect(find.byKey(const ValueKey('line-plot')));
    await t.dragFrom(plot.center, Offset(-box.width, 0));
    await t.pump();
    expect(find.textContaining('PULL 0, 11w ago'), findsOneWidget);
    await _close(t, db);
  });

  testWidgets('no sessions at all shows the empty message', (t) async {
    late AppDatabase db;
    await t.runAsync(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });
    await pumpScreen(t, const StatsScreen(), db: db);
    await _open(t, 'radar');
    expect(
        find.text('Finish a session to fill this panel.'), findsOneWidget);
    await _close(t, db);
  });

  testWidgets('a history failure offers a retry that reloads', (t) async {
    final db = await seededDb(t);
    var calls = 0;
    await t.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        userProfileProvider.overrideWith((ref) => Stream.value(testProfile)),
        historyProvider.overrideWith((ref) async {
          calls++;
          throw StateError('boom');
        }),
      ],
      child: MaterialApp(theme: AppTheme.dark(), home: const StatsScreen()),
    ));
    await settle(t);
    await _open(t, 'radar');
    expect(find.textContaining('Could not load history'), findsOneWidget);
    final before = calls;
    await t.tap(find.text('Retry'));
    await settle(t);
    expect(calls, greaterThan(before));
    await _close(t, db);
  });
}
