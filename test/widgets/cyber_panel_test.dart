import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/cyber_panel.dart';
import 'package:workout_app/widgets/hazard_banner.dart';

Future<void> _pump(WidgetTester t, Widget w) => t.pumpWidget(
  MaterialApp(theme: AppTheme.dark(), home: Scaffold(body: w)),
);

Color? _rule(WidgetTester t) {
  final box = t.widget<Container>(
    find.byKey(const ValueKey('cyber-panel-rule')),
  );
  return (box.decoration! as BoxDecoration).color;
}

void main() {
  testWidgets('CyberPanel shows child with accent rule by default', (t) async {
    await _pump(t, const CyberPanel(child: Text('hi')));
    expect(find.text('hi'), findsOneWidget);
    expect(_rule(t), AppPalette.accent);
  });

  testWidgets('CyberPanel uses the given rule color', (t) async {
    await _pump(
      t,
      const CyberPanel(rule: AppPalette.warn, child: Text('hi')),
    );
    expect(_rule(t), AppPalette.warn);
  });

  testWidgets('HazardBanner shows its child', (t) async {
    await _pump(t, const HazardBanner(child: Text('alert')));
    expect(find.text('alert'), findsOneWidget);
  });
}
