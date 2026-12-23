import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../domain/plan_levels.dart';
import '../domain/plan_lives.dart';
import '../domain/plans.dart';
import 'activity_providers.dart';
import 'database_provider.dart';

typedef ActivePlan = ({
  PlanRunsTableData run,
  WorkoutPlan plan,
  Set<int> done,
  int? next,
  int level,
  bool counted,
  PlanMode mode,
  int lives,
  int maxLives,
  int setbacks,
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
    final mode = PlanMode.fromKey(run.mode);
    final progress = playPlan(
      plan,
      mode,
      await db.planDao.completions(run.id),
      startedAt: run.startedAt,
      now: DateTime.now(),
    );
    final workoutSteps = {
      for (var i = 0; i < plan.steps.length; i++)
        // Finals don't count, so runs from before them keep their level.
        if (!plan.steps[i].isRest && !plan.steps[i].isFinal) i,
    };
    Future<bool> counts(int runId) async => runCounted(
      workoutSteps: workoutSteps,
      sets: await db.planDao.stepSets(runId),
    );
    var level = 1;
    for (final earlier in await db.planDao.runsBefore(plan.key, run.id)) {
      if (level < kMaxPlanLevel && await counts(earlier.id)) level++;
    }
    return (
      run: run,
      plan: plan,
      done: progress.done,
      next: progress.next,
      level: level,
      counted: progress.next == null && await counts(run.id),
      mode: mode,
      lives: progress.lives,
      maxLives: progress.maxLives,
      setbacks: progress.setbacks,
    );
  } catch (e, st) {
    debugPrint('activePlanProvider failed: $e\n$st');
    rethrow;
  }
});
