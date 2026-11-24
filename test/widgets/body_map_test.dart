import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/stat_mapping.dart';
import 'package:workout_app/widgets/body_map.dart';

const _stats = {
  StatKind.push: 72.0,
  StatKind.pull: 31.0,
  StatKind.legs: 58.0,
  StatKind.core: 45.0,
  StatKind.stam: 64.0,
  StatKind.flex: 22.0,
};

/// Pumps a 150 x 300 map (1.5 px per viewBox unit) and returns the taps.
Future<List<StatKind>> _pump(WidgetTester t) async {
  final taps = <StatKind>[];
  await t.pumpWidget(MaterialApp(
    home: Center(
      child: SizedBox(
        width: 150,
        height: 300,
        child: BodyMap(stats: _stats, onRegionTap: taps.add),
      ),
    ),
  ));
  return taps;
}

/// Taps at viewBox coordinates (x, y).
Future<void> _tapBox(WidgetTester t, double x, double y) async {
  final origin = t.getTopLeft(find.byType(BodyMap));
  await t.tapAt(origin + Offset(x * 1.5, y * 1.5));
  await t.pump();
}

void main() {
  testWidgets('chest tap reports PUSH', (t) async {
    final taps = await _pump(t);
    await _tapBox(t, 40, 42);
    expect(taps, [StatKind.push]);
  });

  testWidgets('hip ring tap reports FLEX', (t) async {
    final taps = await _pump(t);
    await _tapBox(t, 50, 100);
    expect(taps, [StatKind.flex]);
  });

  testWidgets('heart, lat strip, abdomen and leg taps', (t) async {
    final taps = await _pump(t);
    await _tapBox(t, 50, 56); // heart
    await _tapBox(t, 28, 55); // left lat strip edge, inflated target
    await _tapBox(t, 50, 75); // abdomen
    await _tapBox(t, 42, 140); // left thigh
    expect(taps, [StatKind.stam, StatKind.pull, StatKind.core, StatKind.legs]);
  });

  testWidgets('taps outside every region report nothing', (t) async {
    final taps = await _pump(t);
    await _tapBox(t, 5, 5);
    await _tapBox(t, 95, 190);
    await _tapBox(t, 50, 15); // head is an outline, not a stat
    expect(taps, isEmpty);
  });

  testWidgets('each region carries a semantics label', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t);
    expect(find.semantics.byLabel('PUSH 72, tap for details'), findsOne);
    expect(find.semantics.byLabel('FLEX 22, tap for details'), findsOne);
    handle.dispose();
  });
}
