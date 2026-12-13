import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database.dart';
import '../domain/week_dots.dart';
import 'database_provider.dart';

final weekActivityProvider = FutureProvider<List<WeekDay>>((ref) async {
  final db = ref.watch(databaseProvider);
  final now = DateTime.now();
  final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
  final trained = await db.sessionDao.trainedDaysSince(monday);
  return weekDots(trained, now);
});

/// Null when nothing was completed yet or the routine was since deleted.
final lastWorkoutProvider =
    FutureProvider<({RoutinesTableData routine, DateTime when})?>((ref) async {
  final db = ref.watch(databaseProvider);
  final session = await db.sessionDao.lastCompletedSession();
  if (session == null) return null;
  final routine = await db.routineDao.getRoutineById(session.routineId);
  // Assessment workouts are not "repeat last" material.
  if (routine == null ||
      routine.source == 'deleted' ||
      routine.style == 'assessment') {
    return null;
  }
  return (routine: routine, when: session.startedAt);
});
