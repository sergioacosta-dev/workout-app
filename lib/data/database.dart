import '../domain/owned_equipment.dart';
import 'connection/connection.dart';
import 'package:drift/drift.dart';
import 'tables/user_profile_table.dart';
import 'tables/exercises_table.dart';
import 'tables/equipment_table.dart';
import 'tables/places_table.dart';
import 'tables/routines_table.dart';
import 'tables/routine_exercises_table.dart';
import 'tables/workout_sessions_table.dart';
import 'tables/session_sets_table.dart';
import 'tables/stretch_sequences_table.dart';
import 'tables/assessments_table.dart';
import 'tables/plan_runs_table.dart';
import 'daos/user_profile_dao.dart';
import 'daos/exercise_dao.dart';
import 'daos/place_dao.dart';
import 'daos/routine_dao.dart';
import 'daos/session_dao.dart';
import 'daos/stretch_dao.dart';
import 'daos/assessment_dao.dart';
import 'daos/plan_dao.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    UserProfileTable,
    ExercisesTable,
    EquipmentTable,
    PlacesTable,
    RoutinesTable,
    RoutineExercisesTable,
    WorkoutSessionsTable,
    SessionSetsTable,
    StretchSequencesTable,
    StretchSequenceItemsTable,
    AssessmentsTable,
    PlanRunsTable,
  ],
  daos: [
    UserProfileDao,
    ExerciseDao,
    PlaceDao,
    RoutineDao,
    SessionDao,
    StretchDao,
    AssessmentDao,
    PlanDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // All or nothing: Drift neither wraps this in a transaction nor records
    // the version until later, and re-running addColumn on a half-upgraded
    // database throws on every launch.
    onUpgrade: (m, from, to) => transaction(() async {
      // A browser can run cached older code against a newer database. Throwing
      // keeps drift from writing the older version back.
      if (from > to) throw StateError('Please close and reopen to update.');
      if (from < 4) {
        await m.createTable(assessmentsTable);
      }
      if (from < 3) {
        await m.addColumn(exercisesTable, exercisesTable.role);
        await m.addColumn(exercisesTable, exercisesTable.tier);
        await m.addColumn(exercisesTable, exercisesTable.progressesTo);
      }
      if (from < 2) {
        await m.createTable(equipmentTable);
        await m.addColumn(exercisesTable, exercisesTable.requiredQty);
        // seedExercises only runs on a fresh DB, so upgraded installs
        // need the bilateral dumbbell backfill here.
        for (final name in const [
          'Dumbbell Bench Press',
          'Overhead Dumbbell Press',
          'Dumbbell Curl',
          'Romanian Deadlift',
        ]) {
          await customStatement(
            'UPDATE exercises SET required_qty = 2 WHERE name = ?',
            [name],
          );
        }
      }
      // Last: it links routines, which the older steps may still reshape.
      if (from < 5) {
        await m.createTable(placesTable);
        await m.addColumn(routinesTable, routinesTable.placeId);
        await _createHomeFromProfile();
      }
      if (from < 6) {
        await m.createTable(planRunsTable);
        await m.addColumn(routinesTable, routinesTable.planRunId);
        await m.addColumn(routinesTable, routinesTable.planStep);
      }
      // Older versions just created plan_runs, with the column already in it.
      if (from == 6) {
        await m.addColumn(planRunsTable, planRunsTable.mode);
      }
      await customStatement('PRAGMA user_version = $to');
    }),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// The single equipment list becomes the place "Home", and every saved
  /// workout (assessments are bodyweight) is linked to it.
  Future<void> _createHomeFromProfile() async {
    final profile = await customSelect(
      'SELECT equipment FROM user_profile LIMIT 1',
    ).getSingleOrNull();
    final raw = profile?.read<String>('equipment') ?? '';
    final home = await into(placesTable).insert(
      PlacesTableCompanion.insert(
        name: 'Home',
        equipment: OwnedEquipment.decode(raw).encode(),
      ),
    );
    await customStatement(
      "UPDATE routines SET place_id = ? WHERE source <> 'assessment'",
      [home],
    );
  }
}
