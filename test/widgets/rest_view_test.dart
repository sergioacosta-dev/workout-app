import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/rest_view.dart';

Widget _host(Widget child) => MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: child),
    );

Future<void> _pumpRest(WidgetTester t, int total, VoidCallback onDone,
    {String title = 'Squat', String? hint}) {
  return t.pumpWidget(_host(RestView(
      totalSec: total, nextTitle: title, nextHint: hint, onDone: onDone)));
}

void main() {
  testWidgets('counts down once per second', (t) async {
    await _pumpRest(t, 10, () {});
    expect(find.text('10'), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    expect(find.text('9'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('calls onDone exactly once at zero', (t) async {
    var done = 0;
    await _pumpRest(t, 2, () => done++);
    await t.pump(const Duration(seconds: 1));
    expect(done, 0);
    await t.pump(const Duration(seconds: 1));
    expect(done, 1);
    await t.pump(const Duration(seconds: 5));
    expect(done, 1);
  });

  testWidgets('skip calls onDone once and stops ticking', (t) async {
    var done = 0;
    await _pumpRest(t, 30, () => done++);
    await t.tap(find.text('Skip rest'));
    await t.pump();
    expect(done, 1);
    await t.pump(const Duration(seconds: 3));
    expect(done, 1);
  });

  testWidgets('-15s clamps at zero and calls onDone', (t) async {
    var done = 0;
    await _pumpRest(t, 10, () => done++);
    await t.tap(find.text('-15s'));
    await t.pump();
    expect(done, 1);
    await t.pump(const Duration(seconds: 3));
    expect(done, 1);
  });

  testWidgets('-15s subtracts fifteen when time remains', (t) async {
    await _pumpRest(t, 40, () {});
    await t.tap(find.text('-15s'));
    await t.pump();
    expect(find.text('25'), findsOneWidget);
  });

  testWidgets('+15s adds fifteen and never exceeds 600', (t) async {
    await _pumpRest(t, 10, () {});
    await t.tap(find.text('+15s'));
    await t.pump();
    expect(find.text('25'), findsOneWidget);

    await t.pumpWidget(_host(const SizedBox()));
    await _pumpRest(t, 595, () {});
    await t.tap(find.text('+15s'));
    await t.pump();
    expect(find.text('600'), findsOneWidget);
  });

  testWidgets('dispose cancels the timer', (t) async {
    var done = 0;
    await _pumpRest(t, 3, () => done++);
    await t.pumpWidget(_host(const SizedBox()));
    await t.pump(const Duration(seconds: 5));
    expect(t.takeException(), isNull);
    expect(done, 0);
  });

  testWidgets('shows the next set title and hint', (t) async {
    await _pumpRest(t, 10, () {}, title: 'Set 2 of 3', hint: 'Last: 8 x 40 kg');
    expect(find.text('Set 2 of 3'), findsOneWidget);
    expect(find.text('Last: 8 x 40 kg'), findsOneWidget);
  });

  testWidgets('a changed totalSec restarts the countdown and onDone fires again',
      (t) async {
    var done = 0;
    await _pumpRest(t, 2, () => done++);
    await t.pump(const Duration(seconds: 2));
    expect(done, 1);

    await _pumpRest(t, 3, () => done++);
    expect(find.text('3'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(done, 2);
    await t.pump(const Duration(seconds: 3));
    expect(done, 2);
    await t.pumpWidget(_host(const SizedBox()));
    expect(t.takeException(), isNull);
  });

  testWidgets('a rebuild with the same totalSec does not restart the countdown',
      (t) async {
    await _pumpRest(t, 10, () {}, title: 'A');
    await t.pump(const Duration(seconds: 3));
    await _pumpRest(t, 10, () {}, title: 'B');
    expect(find.text('7'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
  });
}
