import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../domain/plans.dart';
import 'activity_providers.dart';
import 'database_provider.dart';

typedef ActivePlan = ({
  PlanRunsTableData run,
  WorkoutPlan plan,
  Set<int> done,
  int? next,
});

/// The plan being followed, or null.
final activePlanProvider = FutureProvider.autoDispose<ActivePlan?>((ref) async {
  // The workout screen invalidates this when a workout ends.
  ref.watch(lastWorkoutProvider);
  final db = ref.watch(databaseProvider);
  try {
    final run = await db.planDao.activeRun();
    if (run == null) return null;
    final plan = planByKey(run.planKey);
    if (plan == null) return null;
    final progress = planProgress(
      plan,
      await db.planDao.finishedSteps(run.id),
      startedAt: run.startedAt,
      now: DateTime.now(),
    );
    return (run: run, plan: plan, done: progress.done, next: progress.next);
  } catch (e, st) {
    debugPrint('activePlanProvider failed: $e\n$st');
    rethrow;
  }
});
