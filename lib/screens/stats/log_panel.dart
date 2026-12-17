import 'package:flutter/material.dart';

import '../../domain/training_log.dart';
import '../../domain/weight_units.dart';
import '../../providers/history_provider.dart';
import '../../theme/app_look.dart';
import '../../widgets/charts/line_chart.dart';
import '../../widgets/charts/training_grid.dart';
import 'panel_parts.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String _date(DateTime d) => '${_months[d.month - 1]} ${d.day}';

/// How many personal bests show before "Show all".
const _shortList = 5;

class LogPanel extends StatefulWidget {
  const LogPanel({super.key, required this.history});

  final StatsHistory history;

  @override
  State<LogPanel> createState() => _LogPanelState();
}

class _LogPanelState extends State<LogPanel> {
  GridDay? _day;
  String? _open;
  bool _all = false;

  String _dayText(GridDay? d) {
    if (d == null) return 'Tap a day';
    // The grid ends on the current week, so today is its last day not ahead.
    final today = widget.history.grid.lastWhere((g) => !g.future).day;
    final name = d.day == today ? 'Today' : _date(d.day);
    return d.trained || d.sets > 0 ? '$name: ${d.sets} sets' : '$name: rest';
  }

  String _value(PersonalBest b) => switch (b.kind) {
    BestKind.weight => [
      formatWeight(b.value, widget.history.unit),
      if (b.reps != null) 'x ${b.reps}',
    ].join(' '),
    BestKind.hold => '${b.value.round()} s',
    BestKind.reps => '${b.value.round()} reps',
  };

  Widget _chart(PersonalBest b) {
    final unit = widget.history.unit;
    String text(double v) => switch (b.kind) {
      BestKind.weight => formatWeight(v, unit),
      BestKind.hold => '${v.round()} s',
      BestKind.reps => '${v.round()} reps',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LineChart(
        key: ValueKey('chart-${b.exercise}'),
        values: [
          for (final h in b.history)
            b.kind == BestKind.weight ? fromKg(h.value, unit) : h.value,
        ],
        color: context.look.accent,
        readout: (i) =>
            '${text(b.history[i].value)}, ${_date(b.history[i].at)}',
        semanticsLabel: '${b.exercise} by session',
        height: 90,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final history = widget.history;
    final bests = history.bests;
    final shown = _all ? bests : bests.take(_shortList).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StatPanel(
          title: 'Training grid, 13 weeks',
          trailing: _dayText(_day),
          child: TrainingGrid(
            days: history.grid,
            onDay: (d) => setState(() => _day = d),
          ),
        ),
        StatPanel(
          title: 'Personal bests',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (bests.isEmpty) const Text('No personal bests yet.'),
              for (final b in shown) ...[
                InkWell(
                  key: ValueKey('best-${b.exercise}'),
                  onTap: () => setState(
                      () => _open = _open == b.exercise ? null : b.exercise),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Row(
                      children: [
                        Expanded(flex: 3, child: Text(b.exercise)),
                        const SizedBox(width: 8),
                        Flexible(
                          flex: 2,
                          child: Text(
                            _value(b),
                            textAlign: TextAlign.end,
                            style: TextStyle(color: look.accent),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_open == b.exercise) _chart(b),
              ],
              if (!_all && bests.length > _shortList)
                TextButton(
                  onPressed: () => setState(() => _all = true),
                  child: const Text('Show all'),
                ),
            ],
          ),
        ),
        StatPanel(
          title: 'Totals, 90 days',
          child: Column(
            children: [
              for (final (label, value) in [
                ('Sessions', '${history.totals.sessions}'),
                ('Sets', '${history.totals.sets}'),
                (
                  'Weight lifted',
                  formatWeight(history.totals.liftedKg, history.unit),
                ),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text(label)),
                      Text(value),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
