import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/segment_bar.dart';

void main() {
  testWidgets('marks done, current and todo segments', (t) async {
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.dark(),
      home: const Scaffold(body: SegmentBar(total: 6, current: 2)),
    ));
    expect(find.byKey(const Key('seg-done')), findsNWidgets(2));
    expect(find.byKey(const Key('seg-current')), findsOneWidget);
    expect(find.byKey(const Key('seg-todo')), findsNWidgets(3));
  });
}
