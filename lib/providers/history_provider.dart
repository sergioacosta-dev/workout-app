import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/owned_equipment.dart';
import '../domain/stat_history.dart';
import '../domain/stat_engine.dart';
import '../domain/training_log.dart';
import '../domain/weight_units.dart';
import 'database_provider.dart';
import 'stats_provider.dart';
import 'user_profile_provider.dart';

/// Everything the Radar, Telemetry and Log panels draw.
class StatsHistory {
  const StatsHistory({
    required this.points,
    required this.volume,
    required this.bests,
    required this.grid,
    required this.totals,
    required this.unit,
    required this.hasHistory,
  });

  final List<StatPoint> points;
  final List<({double kg, int sets})> volume;
  final List<PersonalBest> bests;
  final List<GridDay> grid;
  final ({int sessions, int sets, double liftedKg}) totals;
  final WeightUnit unit;
  final bool hasHistory;
}

final historyProvider = FutureProvider<StatsHistory>((ref) async {
  // Whatever refreshes the stats after a workout refreshes this too.
  await ref.watch(statsProvider.future);
  final profile = await ref.watch(userProfileProvider.future);
  final db = ref.read(databaseProvider);
  final now = DateTime.now();
  final everything = DateTime(2000);
  final trained = await db.sessionDao.completedSetsSince(everything);
  final logged = await db.sessionDao
      .completedSetsSince(everything, includeAssessments: true);
  final completed = await db.sessionDao.completionTimes();
  final priors = [
    for (final a in await db.assessmentDao.allSettled())
      StartingPrior(level: a.level, at: a.completedAt),
  ];
  return StatsHistory(
    points: statHistory(trained, priors, now: now),
    volume: weeklyVolume(logged, now: now),
    bests: personalBests(logged),
    grid: trainingGrid(logged, completed, now: now),
    totals: recentTotals(logged, completed,
        since: now.subtract(const Duration(days: kStatsLookbackDays))),
    unit: OwnedEquipment.decode(profile?.equipment ?? '').unit,
    hasHistory: completed.isNotEmpty,
  );
});
