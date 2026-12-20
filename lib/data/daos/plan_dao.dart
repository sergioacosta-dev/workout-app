import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/plan_runs_table.dart';
import '../tables/routines_table.dart';
import '../tables/workout_sessions_table.dart';

part 'plan_dao.g.dart';

@DriftAccessor(tables: [PlanRunsTable, RoutinesTable, WorkoutSessionsTable])
class PlanDao extends DatabaseAccessor<AppDatabase> with _$PlanDaoMixin {
  PlanDao(super.db);

  Future<PlanRunsTableData?> activeRun() =>
      (select(planRunsTable)
            ..where((r) => r.endedAt.isNull())
            ..orderBy([(r) => OrderingTerm.desc(r.id)])
            ..limit(1))
          .getSingleOrNull();

  /// Only one plan runs at a time, so this ends any other.
  Future<int> startRun(String planKey) => transaction(() async {
    await (update(planRunsTable)..where((r) => r.endedAt.isNull())).write(
      PlanRunsTableCompanion(endedAt: Value(DateTime.now())),
    );
    return into(
      planRunsTable,
    ).insert(PlanRunsTableCompanion.insert(planKey: planKey));
  });

  /// Workouts and history stay: only the run is closed.
  Future<void> endRun(int id) =>
      (update(planRunsTable)..where((r) => r.id.equals(id))).write(
        PlanRunsTableCompanion(endedAt: Value(DateTime.now())),
      );

  /// Step index to when its workout was first completed.
  Future<Map<int, DateTime>> finishedSteps(int runId) async {
    final rows =
        await (select(workoutSessionsTable).join([
                innerJoin(
                  routinesTable,
                  routinesTable.id.equalsExp(workoutSessionsTable.routineId),
                ),
              ])
              ..where(
                routinesTable.planRunId.equals(runId) &
                    workoutSessionsTable.completedAt.isNotNull(),
              )
              ..orderBy([OrderingTerm.desc(workoutSessionsTable.completedAt)]))
            .get();
    // Newest first, so the earliest completion is written last and wins.
    return {
      for (final row in rows)
        // Every routine of a run has a step.
        row.readTable(routinesTable).planStep!: row
            .readTable(workoutSessionsTable)
            .completedAt!,
    };
  }

  /// Step index to (planned sets, logged sets) of its best finished session.
  Future<Map<int, (int, int)>> stepSets(int runId) async {
    final routines = await (select(
      routinesTable,
    )..where((r) => r.planRunId.equals(runId))).get();
    final best = <int, (int, int)>{};
    for (final routine in routines) {
      final planned = (await db.routineDao.getRoutineExercises(
        routine.id,
      )).fold<int>(0, (sum, e) => sum + e.sets);
      final sessions =
          await (select(workoutSessionsTable)..where(
                (s) =>
                    s.routineId.equals(routine.id) & s.completedAt.isNotNull(),
              ))
              .get();
      for (final session in sessions) {
        final logged = (await db.sessionDao.getSetsForSession(
          session.id,
        )).length;
        final step = routine.planStep!;
        final old = best[step];
        // Compare the fractions without dividing.
        if (old == null || logged * old.$1 > old.$2 * planned) {
          best[step] = (planned, logged);
        }
      }
    }
    return best;
  }

  /// Every run of [planKey] started before run [id].
  Future<List<PlanRunsTableData>> runsBefore(String planKey, int id) =>
      (select(planRunsTable)..where(
            (r) => r.planKey.equals(planKey) & r.id.isSmallerThanValue(id),
          ))
          .get();

  /// The workout already saved for a day at [placeId], if any. One built for
  /// another place has the wrong equipment.
  Future<RoutinesTableData?> routineForStep(
    int runId,
    int step, {
    int? placeId,
    bool anyPlace = false,
  }) =>
      (select(routinesTable)
            ..where(
              (r) =>
                  r.planRunId.equals(runId) &
                  r.planStep.equals(step) &
                  (anyPlace
                      ? const Constant(true)
                      : placeId == null
                      ? r.placeId.isNull()
                      : r.placeId.equals(placeId)),
            )
            ..orderBy([(r) => OrderingTerm.desc(r.id)])
            ..limit(1))
          .getSingleOrNull();
}
