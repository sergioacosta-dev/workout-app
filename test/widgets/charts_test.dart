import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/charts/line_chart.dart';

Future<void> _pump(WidgetTester t, List<double> values,
    {ScrollController? scroll}) async {
  await t.pumpWidget(MaterialApp(
    theme: AppTheme.of(AppThemeId.hazard),
    home: Scaffold(
      body: ListView(controller: scroll, children: [
        LineChart(
          values: values,
          color: Colors.amber,
          readout: (i) => 'point $i',
          semanticsLabel: 'Trend',
        ),
        const SizedBox(height: 900),
      ]),
    ),
  ));
}

void main() {
  testWidgets('reads the last point, then whichever is dragged to', (t) async {
    await _pump(t, [1, 2, 3, 4]);
    expect(find.text('point 3'), findsOneWidget);
    final box = t.getRect(find.byKey(const ValueKey('line-plot')));
    await t.dragFrom(box.center, Offset(-box.width, 0));
    await t.pump();
    expect(find.text('point 0'), findsOneWidget);
    await t.tapAt(box.centerRight - const Offset(2, 0));
    await t.pump();
    expect(find.text('point 3'), findsOneWidget);
  });

  testWidgets('a vertical drag on the chart scrolls the page', (t) async {
    final scroll = ScrollController();
    await _pump(t, [1, 2, 3], scroll: scroll);
    await t.drag(
        find.byKey(const ValueKey('line-plot')), const Offset(0, -200));
    await t.pump();
    expect(scroll.offset, greaterThan(0));
  });

  testWidgets('one value, zeros and nothing all draw', (t) async {
    for (final v in [<double>[5], <double>[0, 0, 0], <double>[]]) {
      await _pump(t, v);
      expect(t.takeException(), isNull);
    }
  });
}
