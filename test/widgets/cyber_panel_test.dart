import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_look.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/set_dots.dart';
import 'package:workout_app/widgets/cyber_panel.dart';
import 'package:workout_app/widgets/hazard_banner.dart';

Future<void> _pump(
  WidgetTester t,
  Widget w, {
  AppThemeId theme = AppThemeId.hazard,
}) => t.pumpWidget(
  MaterialApp(theme: AppTheme.of(theme), home: Scaffold(body: w)),
);

Material _panelMaterial(WidgetTester t) => t.widget<Material>(
  find.descendant(
    of: find.byType(CyberPanel),
    matching: find.byType(Material),
  ).first,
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
    expect(_rule(t), AppLook.hazard.accent);
  });

  testWidgets('CyberPanel uses the given rule color', (t) async {
    await _pump(
      t,
      CyberPanel(rule: AppLook.hazard.warn, child: const Text('hi')),
    );
    expect(_rule(t), AppLook.hazard.warn);
  });

  testWidgets('HazardBanner shows its child', (t) async {
    await _pump(t, const HazardBanner(child: Text('alert')));
    expect(find.text('alert'), findsOneWidget);
  });

  testWidgets('Blush panels are rounded and soft, with no rule', (t) async {
    await _pump(t, const CyberPanel(child: Text('hi')),
        theme: AppThemeId.blush);
    expect(find.byKey(const ValueKey('cyber-panel-rule')), findsNothing);
    final shape = _panelMaterial(t).shape! as RoundedRectangleBorder;
    expect(shape.borderRadius, BorderRadius.circular(20));
    expect(shape.side.color, AppLook.blush.line);
    final decorated = t.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(CyberPanel),
        matching: find.byType(DecoratedBox),
      ).first,
    );
    expect((decorated.decoration as BoxDecoration).boxShadow,
        AppLook.blush.shadows);
  });

  testWidgets('Minimal panels are one line across the top', (t) async {
    await _pump(t, const CyberPanel(child: Text('hi')),
        theme: AppThemeId.minimal);
    expect(find.byKey(const ValueKey('cyber-panel-rule')), findsNothing);
    final m = _panelMaterial(t);
    expect(m.color, Colors.transparent);
    final border = m.shape! as Border;
    expect(border.top.width, 1);
    expect(border.top.color, AppLook.minimal.text);
    expect(border.bottom, BorderSide.none);
    expect(border.left, BorderSide.none);
  });

  testWidgets('a given rule colour tints the Blush border', (t) async {
    await _pump(
      t,
      CyberPanel(rule: AppLook.blush.warn, child: const Text('hi')),
      theme: AppThemeId.blush,
    );
    final shape = _panelMaterial(t).shape! as RoundedRectangleBorder;
    expect(shape.side.color, AppLook.blush.warn);
  });

  testWidgets('HazardBanner border uses the theme warn colour', (t) async {
    await _pump(t, const HazardBanner(child: Text('alert')),
        theme: AppThemeId.blush);
    final box = t.widget<Container>(
      find.descendant(
        of: find.byType(HazardBanner),
        matching: find.byType(Container),
      ).first,
    );
    final border = (box.decoration! as BoxDecoration).border! as Border;
    expect(border.top.color, AppLook.blush.warn);
  });

  testWidgets('SetDots use the theme accent', (t) async {
    await _pump(t, const SetDots(total: 3, current: 2),
        theme: AppThemeId.minimal);
    final dot = t.widget<Container>(find.byKey(const Key('dot-done')));
    expect((dot.decoration! as BoxDecoration).color, AppLook.minimal.accent);
  });
}
