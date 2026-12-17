import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/training_log.dart';
import 'package:workout_app/domain/weight_units.dart';
import 'package:workout_app/providers/history_provider.dart';
import 'package:workout_app/screens/stats/log_panel.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';

final _now = DateTime(2026, 12, 16, 12); // a Wednesday

PersonalBest _best(String name, BestKind kind, double value, {int? reps}) =>
    PersonalBest(
      exercise: name,
      kind: kind,
      value: value,
      reps: reps,
      lastDone: _now,
      history: [(at: DateTime(2026, 12, 1), value: value)],
    );

StatsHistory _history(List<PersonalBest> bests) => StatsHistory(
      points: const [],
      volume: const [],
      bests: bests,
      grid: trainingGrid(const [], [_now], now: _now),
      totals: (sessions: 31, sets: 412, liftedKg: 1000),
      unit: WeightUnit.kg,
      hasHistory: true,
    );

Future<void> _pump(WidgetTester t, StatsHistory h,
    {double width = 400, double scale = 1}) async {
  t.view.physicalSize = Size(width, 1600);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: AppTheme.of(AppThemeId.hazard),
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: Scaffold(body: LogPanel(history: h)),
    ),
  ));
}

Offset _cell(WidgetTester t, int week, int weekday) {
  final r = t.getRect(find.byKey(const ValueKey('grid-plot')));
  final side = r.width / 13;
  return r.topLeft + Offset((week + 0.5) * side, (weekday - 0.5) * side);
}

void main() {
  testWidgets('tapping a day reads it; future days are ignored', (t) async {
    await _pump(t, _history(const []));
    expect(find.text('Tap a day'), findsOneWidget);
    await t.tapAt(_cell(t, 12, DateTime.wednesday));
    await t.pump();
    expect(find.text('Today: 0 sets'), findsOneWidget);
    await t.tapAt(_cell(t, 12, DateTime.tuesday));
    await t.pump();
    expect(find.text('Dec 15: rest'), findsOneWidget);
    await t.tapAt(_cell(t, 12, DateTime.friday));
    await t.pump();
    expect(find.text('Dec 15: rest'), findsOneWidget);
  });

  testWidgets('bests show five, then all; tapping one charts it', (t) async {
    await _pump(t, _history([
      _best('Press', BestKind.weight, 20, reps: 8),
      _best('Plank', BestKind.hold, 75),
      _best('Push-up', BestKind.reps, 24),
      for (var i = 0; i < 4; i++) _best('Move $i', BestKind.reps, 5),
    ]));
    expect(find.text('20 kg x 8'), findsOneWidget);
    expect(find.text('75 s'), findsOneWidget);
    expect(find.text('24 reps'), findsOneWidget);
    expect(find.text('Move 3'), findsNothing);
    await t.tap(find.text('Show all'));
    await t.pump();
    expect(find.text('Move 3'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('best-Press')));
    await t.pump();
    expect(find.text('20 kg, Dec 1'), findsOneWidget);
  });

  testWidgets('a weight with no reps shows the weight alone', (t) async {
    await _pump(t, _history([_best('Carry', BestKind.weight, 16)]));
    expect(find.text('16 kg'), findsOneWidget);
    expect(find.textContaining(' x '), findsNothing);
  });

  testWidgets('totals', (t) async {
    await _pump(t, _history(const []));
    expect(find.text('31'), findsOneWidget);
    expect(find.text('412'), findsOneWidget);
    expect(find.text('1000 kg'), findsOneWidget);
    expect(find.text('No personal bests yet.'), findsOneWidget);
  });

  testWidgets('a long name and a heavy weight fit a narrow phone', (t) async {
    await _pump(
      t,
      _history([
        _best('Single-arm dumbbell Romanian deadlift to overhead press',
            BestKind.weight, 250, reps: 100),
      ]),
      width: 320,
      scale: 1.3,
    );
    expect(t.takeException(), isNull);
  });
}
