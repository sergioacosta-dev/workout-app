import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/stat_engine.dart';
import '../../domain/stat_mapping.dart';
import '../../theme/app_look.dart';

/// Six axes, one per stat: the solid shape is [now], the dashed one [then].
/// A tap anywhere picks the nearest axis.
class RadarChart extends StatelessWidget {
  const RadarChart({
    super.key,
    required this.now,
    required this.then,
    required this.selected,
    required this.onSelect,
  });

  final Map<StatKind, double> now;
  final Map<StatKind, double> then;
  final StatKind selected;
  final ValueChanged<StatKind> onSelect;

  static double _angle(int i) => -pi / 2 + i * pi / 3;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return AspectRatio(
      aspectRatio: 1.1,
      child: LayoutBuilder(
        builder: (_, c) {
          final centre = Offset(c.maxWidth / 2, c.maxHeight / 2);
          final radius = min(c.maxWidth, c.maxHeight) / 2 - 34;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) {
              final v = d.localPosition - centre;
              final turns = (atan2(v.dy, v.dx) + pi / 2) / (pi / 3);
              onSelect(StatKind.values[turns.round() % 6]);
            },
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter:
                        _RadarPainter(now, then, selected, radius, look),
                  ),
                ),
                for (final k in StatKind.values)
                  Positioned(
                    left: centre.dx +
                        cos(_angle(k.index)) * (radius + 22) -
                        28,
                    top: centre.dy +
                        sin(_angle(k.index)) * (radius + 20) -
                        14,
                    width: 56,
                    height: 28,
                    child: Semantics(
                      button: true,
                      selected: k == selected,
                      label: '${k.name} ${(now[k] ?? 0).round()}, was '
                          '${(then[k] ?? 0).round()}',
                      onTap: () => onSelect(k),
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          k.name.toUpperCase(),
                          style: TextStyle(
                            fontFamily: look.labelFont,
                            color: k == selected ? look.text : look.mute,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter(this.now, this.then, this.selected, this.radius, this.look);

  final Map<StatKind, double> now;
  final Map<StatKind, double> then;
  final StatKind selected;
  final double radius;
  final AppLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    Offset point(int i, double v) =>
        centre +
        Offset.fromDirection(RadarChart._angle(i), radius * v / 100);
    Path shape(double Function(StatKind) v) {
      final p = [
        for (final k in StatKind.values) point(k.index, v(k)),
      ];
      return Path()..addPolygon(p, true);
    }

    Paint stroke(Color c, [double w = 1]) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;

    final grid = stroke(look.outline.withValues(alpha: 0.5));
    for (final ring in [25.0, 50.0, 75.0, 100.0]) {
      canvas.drawPath(shape((_) => ring), grid);
    }
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(centre, point(i, 100), grid);
    }

    final dashed = stroke(look.mute);
    for (final metric in shape((k) => then[k] ?? 0).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 8) {
        canvas.drawPath(metric.extractPath(d, d + 4), dashed);
      }
    }

    final current = shape((k) => now[k] ?? 0);
    canvas.drawPath(
        current, Paint()..color = look.accent.withValues(alpha: 0.22));
    canvas.drawPath(current, stroke(look.accent, 2));
    for (final k in StatKind.values) {
      final v = now[k] ?? 0;
      canvas.drawCircle(
        point(k.index, v),
        k == selected ? 7 : 4,
        Paint()..color = v < kWeakThreshold ? look.warn : look.accent,
      );
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.selected != selected ||
      old.radius != radius ||
      old.look != look ||
      old.now.toString() != now.toString() ||
      old.then.toString() != then.toString();
}
