import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/screens/stats/stats_screen.dart';
import 'package:workout_app/widgets/charts/bar_chart.dart';

import '../support/screen_harness.dart';
import 'stats_screen_test.dart' show pullWeak;

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('tiles, selection shared with radar, weekly bars', (t) async {
    final db = await seededDb(t);
    await pumpScreen(t, const StatsScreen(),
        db: db, stats: pullWeak, size: const Size(400, 1600));
    await t.tap(find.byKey(const ValueKey('panel-telemetry')));
    await settle(t);
    for (final n in ['push', 'pull', 'legs', 'core', 'stam', 'flex']) {
      expect(find.byKey(ValueKey('stat-tile-$n')), findsOneWidget);
    }
    // The seeded session logged nothing, so the history is all zeros.
    expect(find.text('LEGS +0'), findsOneWidget);
    expect(find.text('0 lb, 0 sets, this week'), findsOneWidget);
    expect(find.byType(BarChart), findsOneWidget);
    // The spoken values follow the profile's unit, pounds by default.
    expect(t.widget<BarChart>(find.byType(BarChart)).semanticsLabel,
        'Weight lifted over 12 weeks, lb');

    await t.tap(find.byKey(const ValueKey('stat-tile-legs')));
    await settle(t);
    expect(find.text('LEGS history'), findsOneWidget);

    final bars = t.getRect(find.byKey(const ValueKey('bar-plot')));
    await t.tapAt(bars.centerLeft + const Offset(2, 0));
    await t.pump();
    expect(find.text('0 lb, 0 sets, 11w ago'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('panel-radar')));
    await settle(t);
    expect(find.textContaining('LEGS 0, this week'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(db.close);
  });
}
