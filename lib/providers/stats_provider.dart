import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/stat_engine.dart';
import '../domain/stat_mapping.dart';
import 'database_provider.dart';

/// How far back logged sets count toward the stats.
const int kStatsLookbackDays = 90;

class StatsSnapshot {
  const StatsSnapshot({
    required this.stats,
    required this.weak,
    required this.level,
    required this.xp,
    required this.sessionCount,
    required this.hasHistory,
    this.assessedLevel,
  });

  final Map<StatKind, double> stats;
  final List<StatKind> weak;
  final int level;
  final double xp;
  final int sessionCount;
  final bool hasHistory;

  /// The settled starting-level assessment seeding the stats, if any.
  final int? assessedLevel;
}

final statsProvider = FutureProvider<StatsSnapshot>((ref) async {
  final dao = ref.read(databaseProvider).sessionDao;
  final now = DateTime.now();
  final since = now.subtract(const Duration(days: kStatsLookbackDays));
  final sets = await dao.completedSetsSince(since);
  final sessionCount = await dao.completedCountSince(since);
  final assessed = await ref.read(databaseProvider).assessmentDao.latestSettled();
  final stats = computeStats(
    sets,
    now: now,
    prior: assessed == null
        ? null
        : StartingPrior(level: assessed.level, at: assessed.completedAt),
  );
  final lvl = operatorLevel(stats, sessionCount);
  return StatsSnapshot(
    stats: stats,
    weak: weakStats(stats),
    level: lvl.level,
    xp: lvl.xp,
    sessionCount: sessionCount,
    hasHistory: sets.isNotEmpty,
    assessedLevel: assessed?.level,
  );
});
