import 'package:flutter/material.dart';

import '../../domain/training_log.dart';
import '../../theme/app_look.dart';

/// 13 weeks of days, one column a week, Monday at the top. A tap or sideways
/// drag picks the nearest day that has happened.
class TrainingGrid extends StatelessWidget {
  const TrainingGrid({super.key, required this.days, required this.onDay});

  final List<GridDay> days;
  final ValueChanged<GridDay> onDay;

  void _pick(Offset at, double cell) {
    final week = (at.dx / cell).floor().clamp(0, 12);
    final day = (at.dy / cell).floor().clamp(0, 6);
    final picked = days[week * 7 + day];
    if (!picked.future) onDay(picked);
  }

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final trained = days.where((d) => d.trained || d.sets > 0).length;
    return Semantics(
      label: 'Training grid, 13 weeks, $trained days trained',
      child: LayoutBuilder(
        builder: (_, c) {
          final cell = c.maxWidth / 13;
          return GestureDetector(
            key: const ValueKey('grid-plot'),
            behavior: HitTestBehavior.opaque,
            onTapUp: (d) => _pick(d.localPosition, cell),
            onHorizontalDragStart: (d) => _pick(d.localPosition, cell),
            onHorizontalDragUpdate: (d) => _pick(d.localPosition, cell),
            child: CustomPaint(
              size: Size(c.maxWidth, cell * 7),
              painter: _GridPainter(days, look),
            ),
          );
        },
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.days, this.look);

  final List<GridDay> days;
  final AppLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 13;
    for (var i = 0; i < days.length; i++) {
      final d = days[i];
      if (d.future) continue;
      final alpha = d.sets >= 20
          ? 1.0
          : d.sets >= 10
          ? 0.7
          : d.sets > 0 || d.trained
          ? 0.4
          : 0.0;
      canvas.drawRect(
        Rect.fromLTWH((i ~/ 7) * cell + 1.5, (i % 7) * cell + 1.5,
            cell - 3, cell - 3),
        Paint()
          ..color = alpha == 0
              ? look.cardRaised
              : look.accent.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) =>
      old.days != days || old.look != look;
}
