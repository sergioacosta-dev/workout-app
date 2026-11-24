import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/assessment_ladder.dart';
import '../domain/assessment_workout.dart';
import 'database_provider.dart';

/// Where the user is on the "Find your starting level" ladder.
sealed class AssessmentState {
  const AssessmentState();
}

class NotStarted extends AssessmentState {
  const NotStarted();
}

/// A level is waiting to be tried; [easier] when the last one was too hard.
class Offer extends AssessmentState {
  const Offer(this.level, {required this.easier});
  final int level;
  final bool easier;
}

class Settled extends AssessmentState {
  const Settled(this.level);
  final int level;
}

final assessmentStateProvider = FutureProvider<AssessmentState>((ref) async {
  final dao = ref.read(databaseProvider).assessmentDao;
  final run = await dao.currentRun();
  if (run.isNotEmpty) {
    final attempts = [for (final r in run) AssessmentAttempt(r.level, r.rating)];
    final step = nextStep(attempts);
    final next = step.nextLevel;
    if (next != null) return Offer(next, easier: next < attempts.last.level);
    return Settled(step.settledLevel!);
  }
  final settled = await dao.latestSettled();
  return settled == null ? const NotStarted() : Settled(settled.level);
});

final _levelPattern = RegExp(r'Level (\d+)$');

/// The level an assessment routine was made for, from its name.
int? assessmentLevelOfRoutineName(String name) {
  final m = _levelPattern.firstMatch(name);
  return m == null ? null : int.tryParse(m.group(1)!);
}

/// Creates the assessment routine for [level] (marked style/source
/// 'assessment', so it stays out of saved routines) and opens it.
Future<void> startAssessment(
  WidgetRef ref,
  BuildContext context,
  int level,
) async {
  final db = ref.read(databaseProvider);
  final router = GoRouter.of(context);
  try {
    final name = 'Starting level - Level $level';
    // Reuse this level's routine so repeated taps do not pile up hidden ones.
    for (final r in await db.routineDao.getAllRoutines()) {
      if (r.source == 'assessment' &&
          r.name == name &&
          (await db.routineDao.getRoutineExercises(r.id)).length ==
              kAssessmentMoves[level]!.length) {
        router.push('/workout/${r.id}');
        return;
      }
    }
    final pool = await db.exerciseDao.getAllExercises();
    final workout = assessmentWorkout(level, pool);
    final id = await db.routineDao.createRoutine(
      name: name,
      description: 'Bodyweight assessment, level $level of $kAssessmentLevels',
      style: 'assessment',
      goal: 'Assessment',
      level: 'Beginner',
      equipment: 'None',
      estimatedMinutes: 10,
      source: 'assessment',
    );
    for (var i = 0; i < workout.length; i++) {
      final g = workout[i];
      await db.routineDao.addExerciseToRoutine(
        routineId: id,
        exerciseId: g.exercise.id,
        sortOrder: i,
        sets: g.sets,
        reps: g.reps,
        durationSec: g.durationSec,
        restSec: g.restSec,
      );
    }
    router.push('/workout/$id');
  } catch (e, st) {
    debugPrint('startAssessment failed: $e\n$st');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not start the assessment.')),
      );
    }
  }
}
