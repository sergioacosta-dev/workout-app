import 'package:flutter/material.dart';

import '../theme/app_look.dart';

/// Warning banner: warn-colored border over faint diagonal stripes.
class HazardBanner extends StatelessWidget {
  final Widget child;
  const HazardBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final warn = context.look.warn;
    return CustomPaint(
      painter: _StripePainter(warn.withValues(alpha: 0.12)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(border: Border.all(color: warn)),
        child: child,
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  final Color color;
  const _StripePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final p = Paint()
      ..color = color
      ..strokeWidth = 6;
    for (var x = -size.height; x < size.width; x += 16) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) => old.color != color;
}
