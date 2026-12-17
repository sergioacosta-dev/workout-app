import 'dart:math';

import 'package:flutter/material.dart';

import '../../theme/app_look.dart';

/// A filled line over evenly spaced values. Tap or drag sideways to read one;
/// vertical drags are left to the page.
class LineChart extends StatefulWidget {
  const LineChart({
    super.key,
    required this.values,
    required this.color,
    required this.readout,
    required this.semanticsLabel,
    this.height = 120,
  });

  final List<double> values;
  final Color color;
  final String Function(int i) readout;
  final String semanticsLabel;
  final double height;

  @override
  State<LineChart> createState() => _LineChartState();
}

class _LineChartState extends State<LineChart> {
  int? _picked;

  void _pick(double dx, double width) {
    final n = widget.values.length;
    if (n < 2) return;
    final i = ((dx - 8) / (width - 16) * (n - 1)).round().clamp(0, n - 1);
    setState(() => _picked = i);
  }

  @override
  void didUpdateWidget(LineChart old) {
    super.didUpdateWidget(old);
    if (old.values.length != widget.values.length) _picked = null;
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
              key: const ValueKey('line-plot'),
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) => _pick(d.localPosition.dx, c.maxWidth),
              onHorizontalDragStart: (d) =>
                  _pick(d.localPosition.dx, c.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _pick(d.localPosition.dx, c.maxWidth),
              child: CustomPaint(
                size: Size(c.maxWidth, widget.height),
                painter: _LinePainter(values, i, widget.color, look),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.picked, this.color, this.look);

  final List<double> values;
  final int picked;
  final Color color;
  final AppLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final top = values.reduce(max);
    final scale = top > 0 ? top * 1.15 : 1.0;
    final n = values.length;
    double x(int i) =>
        n < 2 ? size.width / 2 : 8 + i * (size.width - 16) / (n - 1);
    double y(double v) => size.height - 6 - v / scale * (size.height - 12);

    final grid = Paint()
      ..color = look.outline.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    for (var g = 0; g <= 3; g++) {
      final gy = y(scale * g / 3);
      canvas.drawLine(Offset(8, gy), Offset(size.width - 8, gy), grid);
    }

    final line = Path()..moveTo(x(0), y(values[0]));
    for (var i = 1; i < n; i++) {
      line.lineTo(x(i), y(values[i]));
    }
    canvas.drawPath(
      Path.from(line)
        ..lineTo(x(n - 1), y(0))
        ..lineTo(x(0), y(0))
        ..close(),
      Paint()..color = color.withValues(alpha: 0.15),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(x(picked), 4),
      Offset(x(picked), size.height - 6),
      Paint()
        ..color = look.text.withValues(alpha: 0.6)
        ..strokeWidth = 1,
    );
    canvas.drawCircle(
        Offset(x(picked), y(values[picked])), 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.picked != picked ||
      old.color != color ||
      old.look != look ||
      old.values.join(',') != values.join(',');
}
