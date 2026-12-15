import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../domain/stat_engine.dart';
import '../domain/stat_mapping.dart';
import '../theme/app_look.dart';

/// Front-view body diagram. Each stat shades its region (fill opacity
/// `0.14 + 0.78 * value / 100`); stats under [kWeakThreshold] get a warn
/// outline. Shapes are hand-ported from the mockup's 100 x 200 SVG viewBox.
class BodyMap extends StatelessWidget {
  final Map<StatKind, double> stats;
  final void Function(StatKind) onRegionTap;

  /// No data yet: outlines only, no shading, no warnings.
  final bool dimmed;

  const BodyMap({
    super.key,
    required this.stats,
    required this.onRegionTap,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final size = c.biggest;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        // Region taps for screen readers come from the painter's semantics;
        // a whole-map tap action would carry no usable position.
        excludeFromSemantics: true,
        onTapUp: (d) {
          final hit = regionAt(_toBox(size, d.localPosition));
          if (hit != null) onRegionTap(hit);
        },
        child: CustomPaint(
          size: size,
          painter: _BodyPainter(stats, dimmed, onRegionTap, context.look),
        ),
      );
    },
  );
}

/// Scale and offset that fit the 100 x 200 viewBox centered in [size].
(double, Offset) _fit(Size size) {
  final s = size.width / 100 < size.height / 200
      ? size.width / 100
      : size.height / 200;
  return (s, Offset((size.width - 100 * s) / 2, (size.height - 200 * s) / 2));
}

Offset _toBox(Size size, Offset p) {
  final (s, o) = _fit(size);
  return (p - o) / s;
}

// ---- Shapes, viewBox units ------------------------------------------------

Path _mirror(Path p) => p.transform(
  (Matrix4.identity()
        ..translateByDouble(100, 0, 0, 1)
        ..scaleByDouble(-1, 1, 1, 1))
      .storage,
);

Path _pair(Path left) => Path()
  ..addPath(left, Offset.zero)
  ..addPath(_mirror(left), Offset.zero);

// M30 32q-12 1-14 14l4 3q2-9 10-10z (+ mirror)
final _shoulders = _pair(
  Path()
    ..moveTo(30, 32)
    ..relativeQuadraticBezierTo(-12, 1, -14, 14)
    ..relativeLineTo(4, 3)
    ..relativeQuadraticBezierTo(2, -9, 10, -10)
    ..close(),
);

// M31 34q19-6 38 0l-1 20q-18 5-36 0z
final _chest = Path()
  ..moveTo(31, 34)
  ..relativeQuadraticBezierTo(19, -6, 38, 0)
  ..relativeLineTo(-1, 20)
  ..relativeQuadraticBezierTo(-18, 5, -36, 0)
  ..close();

// M30 40l-2 24 6 6 1-26z (+ mirror)
final _lats = _pair(
  Path()
    ..moveTo(30, 40)
    ..relativeLineTo(-2, 24)
    ..relativeLineTo(6, 6)
    ..relativeLineTo(1, -26)
    ..close(),
);

// M36 58q14 4 28 0l-2 34q-12 4-24 0z
final _core = Path()
  ..moveTo(36, 58)
  ..relativeQuadraticBezierTo(14, 4, 28, 0)
  ..relativeLineTo(-2, 34)
  ..relativeQuadraticBezierTo(-12, 4, -24, 0)
  ..close();

final _hips = Path()
  ..addOval(Rect.fromCircle(center: const Offset(50, 100), radius: 13));

// M34 110q16 8 32 0l-3 52h-11l-2-38-2 38H37z M37 166h11l-1 28H39z
// M52 166h11l-2 28h-8z
final _legs = Path()
  ..moveTo(34, 110)
  ..relativeQuadraticBezierTo(16, 8, 32, 0)
  ..lineTo(63, 162)
  ..lineTo(52, 162)
  ..lineTo(50, 124)
  ..lineTo(48, 162)
  ..lineTo(37, 162)
  ..close()
  ..moveTo(37, 166)
  ..lineTo(48, 166)
  ..lineTo(47, 194)
  ..lineTo(39, 194)
  ..close()
  ..moveTo(52, 166)
  ..lineTo(63, 166)
  ..lineTo(61, 194)
  ..lineTo(53, 194)
  ..close();

// M50 52c-3-5-10-2-8 3 1 4 8 8 8 8s7-4 8-8c2-5-5-8-8-3z; the `s` reflects a
// control point equal to the current point, so its first control is (0, 0).
final _heart = Path()
  ..moveTo(50, 52)
  ..relativeCubicTo(-3, -5, -10, -2, -8, 3)
  ..relativeCubicTo(1, 4, 8, 8, 8, 8)
  ..relativeCubicTo(0, 0, 7, -4, 8, -8)
  ..relativeCubicTo(2, -5, -5, -8, -8, -3)
  ..close();

// Non-stat outlines: head, neck, arms (M17 50l-4 44 6 2 5-40z + mirror).
final _outline = Path()
  ..addOval(Rect.fromCircle(center: const Offset(50, 15), radius: 9))
  ..addRect(const Rect.fromLTWH(44, 24, 12, 6))
  ..addPath(
    _pair(
      Path()
        ..moveTo(17, 50)
        ..relativeLineTo(-4, 44)
        ..relativeLineTo(6, 2)
        ..relativeLineTo(5, -40)
        ..close(),
    ),
    Offset.zero,
  );

/// Paint order (back to front); hit testing walks it front to back.
final _regions = <(StatKind, Path)>[
  (StatKind.push, _shoulders),
  (StatKind.push, _chest),
  (StatKind.pull, _lats),
  (StatKind.core, _core),
  (StatKind.flex, _hips),
  (StatKind.legs, _legs),
  (StatKind.stam, _heart),
];

/// The heart and lat strips are small; their taps get this much slack.
const double _touchSlack = 3;

/// Region at viewBox point [p], or null.
@visibleForTesting
StatKind? regionAt(Offset p) {
  for (final (kind, path) in _regions.reversed) {
    final small = kind == StatKind.stam || kind == StatKind.pull;
    final probes = small
        ? const [
            Offset.zero,
            Offset(_touchSlack, 0),
            Offset(-_touchSlack, 0),
            Offset(0, _touchSlack),
            Offset(0, -_touchSlack),
          ]
        : const [Offset.zero];
    if (probes.any((d) => path.contains(p + d))) return kind;
  }
  return null;
}

class _BodyPainter extends CustomPainter {
  final Map<StatKind, double> stats;
  final bool dimmed;
  final void Function(StatKind) onTap;
  final AppLook look;
  _BodyPainter(this.stats, this.dimmed, this.onTap, this.look);

  double _v(StatKind k) => (stats[k] ?? 0).clamp(0.0, 100.0);

  @override
  void paint(Canvas canvas, Size size) {
    final (s, o) = _fit(size);
    canvas
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(s);
    final stroke = Paint()..style = PaintingStyle.stroke;
    canvas.drawPath(
      _outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = look.outline,
    );
    for (final (kind, path) in _regions) {
      final v = _v(kind);
      final weak = !dimmed && v < kWeakThreshold;
      final base = kind == StatKind.stam
          ? look.secondary
          : look.accent;
      if (!dimmed) {
        final alpha = kind == StatKind.stam
            ? 0.4 + v / 100 * 0.6
            : 0.14 + 0.78 * v / 100;
        // Soft glow under strong regions, like the mockup's drop-shadow.
        canvas.drawPath(
          path,
          Paint()
            ..color = base.withValues(alpha: alpha * 0.5)
            ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 3),
        );
        canvas.drawPath(path, Paint()..color = base.withValues(alpha: alpha));
      }
      canvas.drawPath(
        path,
        stroke
          ..strokeWidth = weak ? 1.6 : 0.8
          ..color = dimmed
              ? look.outline
              : weak
              ? look.warn
              : base,
      );
    }
    canvas.restore();
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final (s, o) = _fit(size);
    Rect toLocal(Rect r) =>
        Rect.fromLTRB(r.left * s, r.top * s, r.right * s, r.bottom * s)
            .shift(o);
    return [
      for (final k in StatKind.values)
        CustomPainterSemantics(
          rect: toLocal(
            _regions
                .where((r) => r.$1 == k)
                .map((r) => r.$2.getBounds())
                .reduce((a, b) => a.expandToInclude(b)),
          ),
          properties: SemanticsProperties(
            label: '${k.name.toUpperCase()} ${_v(k).round()}, tap for details',
            button: true,
            onTap: () => onTap(k),
            textDirection: TextDirection.ltr,
          ),
        ),
    ];
  };

  @override
  bool shouldRepaint(_BodyPainter old) =>
      old.dimmed != dimmed || old.look != look || !_sameStats(old.stats);

  @override
  bool shouldRebuildSemantics(_BodyPainter old) => shouldRepaint(old);

  bool _sameStats(Map<StatKind, double> other) =>
      StatKind.values.every((k) => other[k] == stats[k]);
}
