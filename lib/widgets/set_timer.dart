import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/practice_cues.dart';
import '../theme/app_look.dart';

/// Countdown for a timed set with play, pause and stop. Starts paused so the
/// user begins when ready; stop resets to the full time. Never logs the set:
/// "Done set" stays the user's call. Key it per set so it resets between sets.
class SetTimer extends ConsumerStatefulWidget {
  const SetTimer({super.key, required this.seconds});

  final int seconds;

  @override
  ConsumerState<SetTimer> createState() => _SetTimerState();
}

class _SetTimerState extends ConsumerState<SetTimer> {
  late int _remaining = widget.seconds;
  late final _cues = ref.read(practiceCuesProvider);
  Timer? _timer;

  bool get _running => _timer != null;

  @override
  void dispose() {
    _timer?.cancel();
    if (_running) _cues.keepAwake(false);
    super.dispose();
  }

  void _play() {
    if (_remaining == 0) _remaining = widget.seconds; // replay after finishing
    // Playing is a tap, which also lets the browser make sound later.
    _cues.keepAwake(true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining <= 1) {
        _pause(remaining: 0);
        _cues.beep();
        HapticFeedback.vibrate();
      } else {
        setState(() => _remaining--);
      }
    });
    setState(() {});
  }

  void _pause({int? remaining}) {
    _timer?.cancel();
    _cues.keepAwake(false);
    setState(() {
      _timer = null;
      if (remaining != null) _remaining = remaining;
    });
  }

  void _stop() => _pause(remaining: widget.seconds);

  String get _clock =>
      '${_remaining ~/ 60}:${(_remaining % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return Column(
      children: [
        Semantics(
          label: '$_remaining seconds remaining',
          child: Text(
            _clock,
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
              fontFamily: look.labelFont,
              color: _remaining == 0 ? look.accent : null,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filled(
              tooltip: _running ? 'Pause' : 'Play',
              iconSize: 32,
              onPressed: _running ? _pause : _play,
              icon: Icon(_running ? Icons.pause : Icons.play_arrow),
            ),
            const SizedBox(width: 16),
            IconButton.outlined(
              tooltip: 'Stop',
              iconSize: 32,
              onPressed: _remaining == widget.seconds && !_running
                  ? null
                  : _stop,
              icon: const Icon(Icons.stop),
            ),
          ],
        ),
      ],
    );
  }
}
