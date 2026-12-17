import 'dart:math';

import 'package:flutter/material.dart';

import '../../theme/app_look.dart';

/// One bar per value. Tap or drag sideways to read one.
class BarChart extends StatefulWidget {
  const BarChart({
    super.key,
    required this.values,
    required this.readout,
    required this.semanticsLabel,
  });

  final List<double> values;
  final String Function(int i) readout;
  final String semanticsLabel;

  @override
  State<BarChart> createState() => _BarChartState();
}

class _BarChartState extends State<BarChart> {
  int? _picked;

  void _pick(double dx, double width) {
    final n = widget.values.length;
    setState(() => _picked = (dx / width * n).floor().clamp(0, n - 1));
  }

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final values = widget.values;
    if (values.isEmpty) return const SizedBox.shrink();
    final i = min(_picked ?? values.length - 1, values.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.readout(i),
          textAlign: TextAlign.end,
          style: TextStyle(fontFamily: look.labelFont, color: look.accent),
        ),
        const SizedBox(height: 4),
        Semantics(
          label: '${widget.semanticsLabel}: '
              '${values.map((v) => v.round()).join(', ')}',
          child: LayoutBuilder(
            builder: (_, c) => GestureDetector(
              key: const ValueKey('bar-plot'),
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) => _pick(d.localPosition.dx, c.maxWidth),
              onHorizontalDragStart: (d) =>
                  _pick(d.localPosition.dx, c.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _pick(d.localPosition.dx, c.maxWidth),
              child: CustomPaint(
                size: Size(c.maxWidth, 100),
                painter: _BarPainter(values, i, look),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.values, this.picked, this.look);

  final List<double> values;
  final int picked;
  final AppLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final top = values.reduce(max);
    final slot = size.width / values.length;
    for (var i = 0; i < values.length; i++) {
      // A 2px stub keeps an empty week visible and tappable.
      final h = top > 0 ? max(2.0, values[i] / top * size.height) : 2.0;
      canvas.drawRect(
        Rect.fromLTWH(i * slot + 3, size.height - h, slot - 6, h),
        Paint()
          ..color = look.accent.withValues(alpha: i == picked ? 1 : 0.45),
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.picked != picked ||
      old.look != look ||
      old.values.join(',') != values.join(',');
}
