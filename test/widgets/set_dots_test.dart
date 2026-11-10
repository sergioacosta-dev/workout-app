import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/set_dots.dart';

void main() {
  testWidgets('marks done, current and todo dots', (t) async {
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      home: const Scaffold(body: SetDots(total: 3, current: 2)),
    ));
    expect(find.byKey(const Key('dot-done')), findsOneWidget);
    expect(find.byKey(const Key('dot-current')), findsOneWidget);
    expect(find.byKey(const Key('dot-todo')), findsOneWidget);
    expect(find.bySemanticsLabel('Set 2 of 3'), findsOneWidget);
  });
}
