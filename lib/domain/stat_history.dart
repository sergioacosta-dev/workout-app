import 'stat_engine.dart';
import 'stat_mapping.dart';

/// How many weekly points the trend charts show.
const int kHistoryWeeks = 12;

class StatPoint {
  const StatPoint({required this.at, required this.stats});
  final DateTime at;
  final Map<StatKind, double> stats;
}

/// The six stats as they stood at each of the last [kHistoryWeeks] weeks,
/// oldest first, the last one at [now]. Each point sees only its own window of
/// sets and the newest starting level taken by then.
List<StatPoint> statHistory(
  List<SetRecord> sets,
  List<StartingPrior> priors, {
  required DateTime now,
}) => [
  for (var k = kHistoryWeeks - 1; k >= 0; k--)
    _pointAt(now.subtract(Duration(days: 7 * k)), sets, priors),
];

StatPoint _pointAt(
  DateTime at,
  List<SetRecord> sets,
  List<StartingPrior> priors,
) {
  final since = at.subtract(const Duration(days: kStatsLookbackDays));
  StartingPrior? prior;
  for (final p in priors) {
    if (!p.at.isAfter(at) && (prior == null || p.at.isAfter(prior.at))) {
      prior = p;
    }
  }
  return StatPoint(
    at: at,
    stats: computeStats(
      [
        for (final s in sets)
          if (!s.at.isAfter(at) && !s.at.isBefore(since)) s,
      ],
      now: at,
      prior: prior,
    ),
  );
}
