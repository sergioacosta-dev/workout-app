import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/routines_table.dart';
import '../tables/routine_exercises_table.dart';
import '../tables/workout_sessions_table.dart';
import '../tables/session_sets_table.dart';

part 'routine_dao.g.dart';

@DriftAccessor(tables: [
  RoutinesTable,
  RoutineExercisesTable,
  WorkoutSessionsTable,
  SessionSetsTable,
])
class RoutineDao extends DatabaseAccessor<AppDatabase>
    with _$RoutineDaoMixin {
  RoutineDao(super.db);

  Future<List<RoutinesTableData>> getAllRoutines() =>
      select(routinesTable).get();

  Future<RoutinesTableData?> getRoutineById(int id) =>
      (select(routinesTable)..where((r) => r.id.equals(id))).getSingleOrNull();

  Future<List<RoutinesTableData>> filterRoutines({
    String? goal,
    String? level,
    String? equipment,
    String? style,
  }) {
    final query = select(routinesTable);
    query.where((r) {
      Expression<bool> condition = const Constant(true);
      if (goal != null) condition = condition & r.goal.equals(goal);
      if (level != null) condition = condition & r.level.equals(level);
      if (equipment != null) condition = condition & r.equipment.equals(equipment);
      if (style != null) condition = condition & r.style.equals(style);
      return condition;
    });
    return query.get();
  }

  Future<List<RoutineExercisesTableData>> getRoutineExercises(int routineId) =>
      (select(routineExercisesTable)
            ..where((re) => re.routineId.equals(routineId))
            ..orderBy([(re) => OrderingTerm.asc(re.sortOrder)]))
          .get();

  Future<int> createRoutine({
    required String name,
    required String description,
    required String style,
    required String goal,
    required String level,
    required String equipment,
    required int estimatedMinutes,
    String source = 'custom',
    int? placeId,
    int? planRunId,
    int? planStep,
  }) =>
      into(routinesTable).insert(RoutinesTableCompanion.insert(
        name: name,
        description: description,
        source: source,
        style: style,
        goal: goal,
        level: level,
        equipment: equipment,
        estimatedMinutes: estimatedMinutes,
        placeId: Value(placeId),
        planRunId: Value(planRunId),
        planStep: Value(planStep),
      ));

  Future<void> addExerciseToRoutine({
    required int routineId,
    required int exerciseId,
    required int sortOrder,
    int sets = 3,
    int? reps,
    int? durationSec,
    int restSec = 60,
  }) =>
      into(routineExercisesTable).insert(RoutineExercisesTableCompanion.insert(
        routineId: routineId,
        exerciseId: exerciseId,
        sortOrder: sortOrder,
        sets: Value(sets),
        reps: Value(reps),
        durationSec: Value(durationSec),
        restSec: Value(restSec),
      ));

  Future<void> updateRoutine({
    required int id,
    required String name,
    required String description,
    required String style,
    required String goal,
    required String level,
    required String equipment,
    required int estimatedMinutes,
  }) =>
      (update(routinesTable)..where((r) => r.id.equals(id))).write(
        RoutinesTableCompanion(
          name: Value(name),
          description: Value(description),
          style: Value(style),
          goal: Value(goal),
          level: Value(level),
          equipment: Value(equipment),
          estimatedMinutes: Value(estimatedMinutes),
        ),
      );

  // Edit mode rebuilds the exercise list from scratch rather than diffing —
  // the builder screen doesn't track per-row identity across edits, only an
  // ordered list, so clear-and-reinsert is the only option that can't drift
  // out of sync with sortOrder.
  Future<void> clearRoutineExercises(int routineId) =>
      (delete(routineExercisesTable)..where((re) => re.routineId.equals(routineId))).go();

  Future<int> duplicateRoutine(int sourceId) async {
    return transaction(() async {
      final source = await (select(routinesTable)..where((r) => r.id.equals(sourceId)))
          .getSingle();
      final sourceExercises = await (select(routineExercisesTable)
            ..where((re) => re.routineId.equals(sourceId))
            ..orderBy([(re) => OrderingTerm.asc(re.sortOrder)]))
          .get();

      final newId = await into(routinesTable).insert(RoutinesTableCompanion.insert(
        name: '${source.name} (Copy)',
        description: source.description,
        source: 'custom',
        style: source.style,
        goal: source.goal,
        level: source.level,
        equipment: source.equipment,
        estimatedMinutes: source.estimatedMinutes,
        placeId: Value(source.placeId),
      ));

      for (final re in sourceExercises) {
        await into(routineExercisesTable).insert(RoutineExercisesTableCompanion.insert(
          routineId: newId,
          exerciseId: re.exerciseId,
          sortOrder: re.sortOrder,
          sets: Value(re.sets),
          reps: Value(re.reps),
          durationSec: Value(re.durationSec),
          restSec: Value(re.restSec),
        ));
      }

      return newId;
    });
  }

  /// Removes a saved routine without touching training history. Stats and the
  /// week dots are computed from sessions, so a routine that has a completed one
  /// is only hidden (source 'deleted').
  Future<void> deleteRoutine(int id) async {
    await transaction(() async {
      final done = await (select(workoutSessionsTable)
            ..where((s) => s.routineId.equals(id) & s.completedAt.isNotNull())
            ..limit(1))
          .get();
      if (done.isNotEmpty) {
        await (update(routinesTable)..where((r) => r.id.equals(id)))
            .write(const RoutinesTableCompanion(source: Value('deleted')));
        return;
      }
      final sessionIds = await (select(workoutSessionsTable)
            ..where((s) => s.routineId.equals(id)))
          .map((s) => s.id)
          .get();
      for (final sessionId in sessionIds) {
        await (delete(sessionSetsTable)
              ..where((s) => s.sessionId.equals(sessionId)))
            .go();
      }
      await (delete(workoutSessionsTable)..where((s) => s.routineId.equals(id)))
          .go();
      await (delete(routineExercisesTable)
            ..where((re) => re.routineId.equals(id)))
          .go();
      await (delete(routinesTable)..where((r) => r.id.equals(id))).go();
    });
  }
}
