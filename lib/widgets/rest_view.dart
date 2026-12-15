import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_look.dart';
import 'cyber_panel.dart';

const kRestStepSec = 15;
const kRestMaxSec = 600;

/// Countdown ring between sets. Calls [onDone] exactly once, when the
/// remaining time reaches zero or the user taps "Skip rest".
class RestView extends StatefulWidget {
  const RestView({
    super.key,
    required this.totalSec,
    required this.nextTitle,
    this.nextHint,
    required this.onDone,
  });

  final int totalSec;
  final String nextTitle;
  final String? nextHint;
  final VoidCallback onDone;

  @override
  State<RestView> createState() => _RestViewState();
}

class _RestViewState extends State<RestView> {
  late int _remaining;
  late int _total;
  Timer? _timer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  // Seeds the countdown from widget.totalSec and (re)starts the single timer.
  void _start() {
    _remaining = widget.totalSec.clamp(0, kRestMaxSec);
    _total = math.max(_remaining, 1);
    _finished = false;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void didUpdateWidget(RestView old) {
    super.didUpdateWidget(old);
    if (old.totalSec != widget.totalSec) _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (!mounted || _finished) return;
    _setRemaining(_remaining - 1);
  }

  void _adjust(int delta) {
    if (!mounted || _finished) return;
    _setRemaining(_remaining + delta);
  }

  void _setRemaining(int value) {
    final next = value.clamp(0, kRestMaxSec);
    if (next == 0) {
      _finish();
      return;
    }
    setState(() {
      _remaining = next;
      _total = math.max(_total, next);
    });
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();
    if (mounted) setState(() => _remaining = 0);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final look = context.look;
    const stepStyle = ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(64, 48)));

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Rest', style: text.titleMedium),
          const SizedBox(height: 16),
          SizedBox(
            width: 220,
            height: 220,
            child: CustomPaint(
              painter: _RingPainter(
                progress: _remaining / _total,
                track: look.line,
                arc: look.accent,
              ),
              child: Center(
                child: Semantics(
                  label: '$_remaining seconds remaining',
                  child: Text('$_remaining',
                      style: text.displayLarge
                          ?.copyWith(fontFamily: look.labelFont)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                style: stepStyle,
                onPressed: () => _adjust(-kRestStepSec),
                child: const Text('-15s'),
              ),
              const SizedBox(width: 16),
              OutlinedButton(
                style: stepStyle,
                onPressed: () => _adjust(kRestStepSec),
                child: const Text('+15s'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: CyberPanel(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Next',
                      style:
                          text.labelMedium?.copyWith(color: look.mute)),
                  const SizedBox(height: 4),
                  Text(widget.nextTitle, style: text.titleMedium),
                  if (widget.nextHint != null)
                    Text(widget.nextHint!, style: text.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _finish,
              child: const Text('Skip rest'),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.track, required this.arc});

  final double progress;
  final Color track;
  final Color arc;

  static const _stroke = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(_stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint..color = track);
    canvas.drawArc(
        rect, -math.pi / 2, 2 * math.pi * progress.clamp(0.0, 1.0), false,
        paint..color = arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.track != track || old.arc != arc;
}
