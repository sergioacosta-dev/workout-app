import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hands-free help during practice.
abstract class PracticeCues {
  Future<void> beep();
  Future<void> keepAwake(bool on);
}

/// Backed by a few lines of Android code in MainActivity. Failures are logged
/// and ignored: the on-screen guide works without them.
class PlatformPracticeCues implements PracticeCues {
  static const _channel = MethodChannel('workout_app/practice');

  @override
  Future<void> beep() => _call('beep');

  @override
  Future<void> keepAwake(bool on) => _call('keepAwake', on);

  Future<void> _call(String method, [Object? argument]) async {
    try {
      await _channel.invokeMethod<void>(method, argument);
    } on PlatformException catch (e) {
      debugPrint('practice cue $method failed: $e');
    } on MissingPluginException catch (e) {
      debugPrint('practice cue $method unavailable: $e');
    }
  }
}

final practiceCuesProvider = Provider<PracticeCues>(
  (ref) => PlatformPracticeCues(),
);
