import 'package:flutter/material.dart';

import '../../domain/stat_engine.dart';
import '../../domain/stat_mapping.dart';
import '../../domain/weight_units.dart';
import '../../providers/history_provider.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/charts/bar_chart.dart';
import '../../widgets/charts/line_chart.dart';
import '../../widgets/cyber_panel.dart';
import 'panel_parts.dart';

class TelemetryPanel extends StatelessWidget {
  const TelemetryPanel({
    super.key,
    required this.snapshot,
    required this.history,
    required this.selected,
    required this.onSelect,
  });

  final StatsSnapshot snapshot;
  final StatsHistory history;
  final StatKind selected;
  final ValueChanged<StatKind> onSelect;

  List<double> _trend(StatKind k) => [
    for (final p in history.points) p.stats[k] ?? 0.0,
  ];

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final trend = _trend(selected);
    final name = selected.name.toUpperCase();
    final volume = history.volume;
    Color colorOf(double v) => v < kWeakThreshold ? look.warn : look.accent;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < StatKind.values.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                for (final k in StatKind.values.sublist(i, i + 2)) ...[
                  if (k.index.isOdd) const SizedBox(width: 8),
                  Expanded(
                    child: _Tile(
                      kind: k,
                      trend: _trend(k),
                      color: colorOf(_trend(k).last),
                      selected: k == selected,
                      onTap: () => onSelect(k),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 4),
        StatPanel(
          title: '$name history',
          note: trend.last < kWeakThreshold
              ? 'Below ${kWeakThreshold.round()}. Train it to clear the flag.'
              : 'Drag to read a week.',
          child: LineChart(
            values: trend,
            color: colorOf(trend.last),
            readout: (i) => '${trend[i].round()}, ${weeksAgo(i)}',
            semanticsLabel: '$name over 12 weeks',
          ),
        ),
        StatPanel(
          title: 'Weight lifted per week',
          child: BarChart(
            values: [for (final w in volume) fromKg(w.kg, history.unit)],
            readout: (i) =>
                '${formatWeight(volume[i].kg, history.unit)}, '
                '${volume[i].sets} sets, ${weeksAgo(i)}',
            semanticsLabel:
                'Weight lifted over 12 weeks, ${history.unit.name}',
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.kind,
    required this.trend,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final StatKind kind;
  final List<double> trend;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final theme = Theme.of(context).textTheme;
    final now = trend.last.round();
    final change = now - trend[kFourWeeksAgo].round();
    final signed = change < 0 ? '$change' : '+$change';
    final name = kind.name.toUpperCase();
    return Semantics(
      button: true,
      selected: selected,
      label: '$name $now, $signed in 4 weeks',
      onTap: onTap,
      excludeSemantics: true,
      child: CyberPanel(
        key: ValueKey('stat-tile-${kind.name}'),
        rule: selected ? look.accent : look.line,
        onTap: onTap,
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$name $signed',
              style: theme.bodySmall?.copyWith(
                fontFamily: look.labelFont,
                color: selected ? look.text : look.mute,
              ),
            ),
            Text(
              '$now',
              style: theme.headlineMedium?.copyWith(
                fontFamily: look.labelFont,
                color: color,
              ),
            ),
            SizedBox(
              height: 24,
              child: CustomPaint(painter: _Spark(trend, color)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A stat's 12 weeks on the fixed 0..100 scale.
class _Spark extends CustomPainter {
  _Spark(this.values, this.color);

  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final p = Offset(
        i * size.width / (values.length - 1),
        size.height - 1 - values[i] / 100 * (size.height - 2),
      );
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_Spark old) =>
      old.color != color || old.values.join(',') != values.join(',');
}
