import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/workout_sessions_table.dart';
import '../tables/session_sets_table.dart';

part 'session_dao.g.dart';

@DriftAccessor(tables: [WorkoutSessionsTable, SessionSetsTable])
class SessionDao extends DatabaseAccessor<AppDatabase>
    with _$SessionDaoMixin {
  SessionDao(super.db);

  Future<int> startSession(int routineId) =>
      into(workoutSessionsTable).insert(WorkoutSessionsTableCompanion.insert(
        routineId: routineId,
        startedAt: DateTime.now(),
      ));

  Future<WorkoutSessionsTableData?> getSession(int id) =>
      (select(workoutSessionsTable)..where((s) => s.id.equals(id)))
          .getSingleOrNull();

  Future<void> completeSession(int id) =>
      (update(workoutSessionsTable)..where((s) => s.id.equals(id)))
          .write(WorkoutSessionsTableCompanion(
              completedAt: Value(DateTime.now())));

  Future<void> logSet({
    required int sessionId,
    required int exerciseId,
    required int setNumber,
    int? reps,
    double? weightKg,
    int? holdSec,
  }) =>
      into(sessionSetsTable).insert(SessionSetsTableCompanion.insert(
        sessionId: sessionId,
        exerciseId: exerciseId,
        setNumber: setNumber,
        reps: Value(reps),
        weightKg: Value(weightKg),
        holdSec: Value(holdSec),
        completed: const Value(true),
      ));

  Future<List<SessionSetsTableData>> getSetsForSession(int sessionId) =>
      (select(sessionSetsTable)
            ..where((s) => s.sessionId.equals(sessionId)))
          .get();

  Future<List<WorkoutSessionsTableData>> getCompletedSessions() =>
      (select(workoutSessionsTable)
            ..where((s) => s.completedAt.isNotNull())
            ..orderBy([(s) => OrderingTerm.desc(s.startedAt)]))
          .get();
}
