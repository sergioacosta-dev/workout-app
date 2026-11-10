import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/rep_stepper.dart';

Widget _host(int value, ValueChanged<int> cb, {int min = 1, int max = 99}) =>
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(
        body: RepStepper(value: value, onChanged: cb, min: min, max: max),
      ),
    );

void main() {
  testWidgets('plus and minus report value +/- 1', (t) async {
    final calls = <int>[];
    await t.pumpWidget(_host(10, calls.add));
    await t.tap(find.byTooltip('More'));
    await t.tap(find.byTooltip('Fewer'));
    expect(calls, [11, 9]);
  });

  testWidgets('shows the value and a 48px minimum tap target', (t) async {
    await t.pumpWidget(_host(12, (_) {}));
    expect(find.text('12'), findsOneWidget);
    expect(find.text('reps'), findsOneWidget);
    expect(t.getSize(find.byTooltip('More')).shortestSide, greaterThanOrEqualTo(48));
  });

  testWidgets('disabled at min and max', (t) async {
    final calls = <int>[];
    await t.pumpWidget(_host(1, calls.add, min: 1, max: 1));
    await t.tap(find.byTooltip('More'), warnIfMissed: false);
    await t.tap(find.byTooltip('Fewer'), warnIfMissed: false);
    expect(calls, isEmpty);
  });
}
