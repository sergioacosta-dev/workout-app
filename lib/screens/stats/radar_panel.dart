import 'package:flutter/material.dart';

import '../../domain/stat_engine.dart';
import '../../domain/stat_mapping.dart';
import '../../providers/history_provider.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/charts/line_chart.dart';
import '../../widgets/charts/radar_chart.dart';
import 'panel_parts.dart';

class RadarPanel extends StatelessWidget {
  const RadarPanel({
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

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final points = history.points;
    final trend = [for (final p in points) p.stats[selected] ?? 0.0];
    final name = selected.name.toUpperCase();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StatPanel(
          title: 'Level ${snapshot.level.toString().padLeft(2, '0')}',
          trailing: '${(snapshot.xp * 100).round()}% to next',
          child: LinearProgressIndicator(
            value: snapshot.xp.clamp(0, 1),
            minHeight: 8,
            backgroundColor: look.ink,
          ),
        ),
        StatPanel(
          title: 'Six-stat radar',
          trailing: '$name ${trend.last.round()}',
          note: 'Dashed line is 4 weeks ago.',
          child: RadarChart(
            now: points.last.stats,
            then: points[kFourWeeksAgo].stats,
            selected: selected,
            onSelect: onSelect,
          ),
        ),
        StatPanel(
          title: '12 week trend',
          note: 'Drag across the line. Tap the radar to switch stat.',
          child: LineChart(
            values: trend,
            color: trend.last < kWeakThreshold ? look.warn : look.accent,
            readout: (i) => '$name ${trend[i].round()}, ${weeksAgo(i)}',
            semanticsLabel: '$name over 12 weeks',
          ),
        ),
      ],
    );
  }
}
