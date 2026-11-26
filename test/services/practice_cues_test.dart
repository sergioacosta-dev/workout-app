import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/services/practice_cues.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('workout_app/practice');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('sends beep and keepAwake to the platform', () async {
    final calls = <(String, Object?)>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add((call.method, call.arguments));
      return null;
    });
    final cues = PlatformPracticeCues();
    await cues.beep();
    await cues.keepAwake(true);
    await cues.keepAwake(false);
    expect(calls, [('beep', null), ('keepAwake', true), ('keepAwake', false)]);
  });

  test('a failing platform call does not throw', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'beep_failed'),
    );
    await PlatformPracticeCues().beep();
    await PlatformPracticeCues().keepAwake(true);
  });

  test('a missing platform side does not throw', () async {
    await PlatformPracticeCues().beep();
    await PlatformPracticeCues().keepAwake(false);
  });
}
