import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../practice_cues.dart';

/// Nothing to prepare on a phone.
void initPlatform() {}

/// Backed by a few lines of Android code in MainActivity.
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
