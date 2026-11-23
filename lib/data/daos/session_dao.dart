import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/workout_sessions_table.dart';
import '../tables/session_sets_table.dart';
import '../tables/exercises_table.dart';
import '../../domain/stat_engine.dart';

part 'session_dao.g.dart';

/// What the user did last time for an exercise (final set's values).
class LastPerformance {
  const LastPerformance(
      {required this.sets, this.reps, this.weightKg, this.holdSec});
  final int sets;
  final int? reps;
  final double? weightKg;
  final int? holdSec;
}

@DriftAccessor(tables: [WorkoutSessionsTable, SessionSetsTable, ExercisesTable])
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

  Future<LastPerformance?> lastPerformance(int exerciseId,
      {required int excludeSessionId}) async {
    // Newest finished session containing the exercise (id breaks same-second ties).
    final query = select(workoutSessionsTable).join([
      innerJoin(sessionSetsTable,
          sessionSetsTable.sessionId.equalsExp(workoutSessionsTable.id)),
    ])
      ..where(workoutSessionsTable.completedAt.isNotNull() &
          workoutSessionsTable.id.equals(excludeSessionId).not() &
          sessionSetsTable.exerciseId.equals(exerciseId))
      ..orderBy([
        OrderingTerm.desc(workoutSessionsTable.startedAt),
        OrderingTerm.desc(workoutSessionsTable.id),
        OrderingTerm.desc(sessionSetsTable.setNumber),
      ]);
    final rows = await query.get();
    if (rows.isEmpty) return null;
    final sessionId = rows.first.readTable(workoutSessionsTable).id;
    final sets = rows
        .where((r) => r.readTable(workoutSessionsTable).id == sessionId)
        .map((r) => r.readTable(sessionSetsTable))
        .toList();
    final last = sets.first; // highest setNumber
    return LastPerformance(
        sets: sets.length,
        reps: last.reps,
        weightKg: last.weightKg,
        holdSec: last.holdSec);
  }

  /// Completes a session that has logged sets; discards an empty one.
  Future<void> finishEarly(int sessionId) async {
    final logged = await (select(sessionSetsTable)
          ..where((s) => s.sessionId.equals(sessionId))
          ..limit(1))
        .get();
    if (logged.isEmpty) {
      await (delete(workoutSessionsTable)
            ..where((s) => s.id.equals(sessionId)))
          .go();
    } else {
      await completeSession(sessionId);
    }
  }

  Future<List<WorkoutSessionsTableData>> _completedSince(DateTime since) =>
      (select(workoutSessionsTable)
            ..where((s) =>
                s.completedAt.isNotNull() &
                s.startedAt.isBiggerOrEqualValue(since)))
          .get();

  Future<Set<DateTime>> trainedDaysSince(DateTime since) async => {
        for (final s in await _completedSince(since))
          DateTime(s.startedAt.year, s.startedAt.month, s.startedAt.day),
      };

  Future<int> completedCountSince(DateTime since) async =>
      (await _completedSince(since)).length;

  /// Completed sets of completed sessions finished at or after [since], each
  /// stamped with its session's completedAt (input for the stat engine).
  Future<List<SetRecord>> completedSetsSince(DateTime since) async {
    final query = select(sessionSetsTable).join([
      innerJoin(workoutSessionsTable,
          workoutSessionsTable.id.equalsExp(sessionSetsTable.sessionId)),
      innerJoin(exercisesTable,
          exercisesTable.id.equalsExp(sessionSetsTable.exerciseId)),
    ])
      ..where(sessionSetsTable.completed.equals(true) &
          workoutSessionsTable.completedAt.isNotNull() &
          workoutSessionsTable.completedAt.isBiggerOrEqualValue(since));
    return [
      for (final r in await query.get())
        SetRecord(
          exercise: r.readTable(exercisesTable),
          at: r.readTable(workoutSessionsTable).completedAt!,
          reps: r.readTable(sessionSetsTable).reps,
          weightKg: r.readTable(sessionSetsTable).weightKg,
          holdSec: r.readTable(sessionSetsTable).holdSec,
        ),
    ];
  }

  Future<WorkoutSessionsTableData?> lastCompletedSession() =>
      (select(workoutSessionsTable)
            ..where((s) => s.completedAt.isNotNull())
            ..orderBy([
              (s) => OrderingTerm.desc(s.startedAt),
              (s) => OrderingTerm.desc(s.id),
            ])
            ..limit(1))
          .getSingleOrNull();
}
