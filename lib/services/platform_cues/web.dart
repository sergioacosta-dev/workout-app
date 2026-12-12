import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import '../practice_cues.dart';

web.AudioContext? _audio;

/// Call once at start. Browsers only allow sound that was unlocked inside a
/// tap, and may throw away site data unless asked to keep it.
void initPlatform() {
  // On touch screens only the end of a tap counts as permission to play sound.
  final unlock = ((web.Event _) {
    _unlockSound();
  }).toJS;
  for (final type in ['pointerup', 'touchend', 'click']) {
    web.document.addEventListener(type, unlock, true.toJS);
  }
  _keepData();
}

Future<void> _unlockSound() async {
  try {
    final audio = _audio ??= web.AudioContext();
    if (audio.state != 'running') await audio.resume().toDart;
  } catch (e) {
    debugPrint('could not unlock sound: $e');
  }
}

Future<void> _keepData() async {
  try {
    final kept = (await web.window.navigator.storage.persist().toDart).toDart;
    debugPrint('persistent storage: $kept');
  } catch (e) {
    debugPrint('persistent storage unavailable: $e');
  }
}

class PlatformPracticeCues implements PracticeCues {
  PlatformPracticeCues() {
    // The browser drops the wake lock whenever the app is hidden.
    web.document.addEventListener(
      'visibilitychange',
      ((web.Event _) {
        if (_awake && web.document.visibilityState == 'visible') _lockScreen();
      }).toJS,
    );
  }

  var _awake = false;
  web.WakeLockSentinel? _lock;

  @override
  Future<void> beep() async {
    final audio = _audio;
    if (audio == null) return;
    try {
      final tone = audio.createOscillator();
      final volume = audio.createGain();
      tone.frequency.value = 880;
      volume.gain.value = 0.3;
      tone.connect(volume);
      volume.connect(audio.destination);
      tone.start();
      tone.stop(audio.currentTime + 0.15);
    } catch (e) {
      debugPrint('practice cue beep failed: $e');
    }
  }

  @override
  Future<void> keepAwake(bool on) async {
    _awake = on;
    if (on) {
      _unlockSound();
      return _lockScreen();
    }
    final lock = _lock;
    _lock = null;
    try {
      await lock?.release().toDart;
    } catch (e) {
      debugPrint('practice cue release failed: $e');
    }
  }

  Future<void> _lockScreen() async {
    try {
      final lock = await web.window.navigator.wakeLock.request('screen').toDart;
      if (_awake) {
        _lock = lock;
      } else {
        await lock.release().toDart;
      }
    } catch (e) {
      debugPrint('practice cue keepAwake failed: $e');
    }
  }
}
