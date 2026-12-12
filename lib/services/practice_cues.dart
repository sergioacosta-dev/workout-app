import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'platform_cues/native.dart'
    if (dart.library.js_interop) 'platform_cues/web.dart';

export 'platform_cues/native.dart'
    if (dart.library.js_interop) 'platform_cues/web.dart';

/// Hands-free help during practice. Failures are logged and ignored: the
/// on-screen guide works without them.
abstract class PracticeCues {
  Future<void> beep();
  Future<void> keepAwake(bool on);
}

final practiceCuesProvider = Provider<PracticeCues>(
  (ref) => PlatformPracticeCues(),
);
