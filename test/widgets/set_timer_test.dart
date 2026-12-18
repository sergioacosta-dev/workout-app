import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/services/practice_cues.dart';
import 'package:workout_app/theme/app_theme.dart';
import 'package:workout_app/widgets/set_timer.dart';

class FakeCues implements PracticeCues {
  var beeps = 0;
  var awake = false;
  @override
  Future<void> beep() async => beeps++;
  @override
  Future<void> keepAwake(bool on) async => awake = on;
}

late FakeCues cues;

Widget _host(int s) => ProviderScope(
      overrides: [practiceCuesProvider.overrideWithValue(cues)],
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: SetTimer(seconds: s)),
      ),
    );

void main() {
  setUp(() => cues = FakeCues());

  testWidgets('waits for play, pauses, stop resets', (t) async {
    await t.pumpWidget(_host(30));
    expect(find.text('0:30'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('0:30'), findsOneWidget); // not started yet

    await t.tap(find.byTooltip('Play'));
    expect(cues.awake, isTrue);
    await t.pump(const Duration(seconds: 2));
    expect(find.text('0:28'), findsOneWidget);

    await t.tap(find.byTooltip('Pause'));
    expect(cues.awake, isFalse);
    expect(cues.beeps, 0);
    await t.pump(const Duration(seconds: 5));
    expect(find.text('0:28'), findsOneWidget);

    await t.tap(find.byTooltip('Stop'));
    await t.pump();
    expect(find.text('0:30'), findsOneWidget);
  });

  testWidgets('stops at zero and can replay', (t) async {
    await t.pumpWidget(_host(2));
    await t.tap(find.byTooltip('Play'));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('0:00'), findsOneWidget);
    expect(cues.beeps, 1);
    expect(cues.awake, isFalse);
    expect(find.byTooltip('Play'), findsOneWidget);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('0:00'), findsOneWidget);
    await t.tap(find.byTooltip('Play'));
    await t.pump();
    expect(find.text('0:02'), findsOneWidget);
    await t.tap(find.byTooltip('Pause')); // leave no timer running
    await t.pump();
  });
}
