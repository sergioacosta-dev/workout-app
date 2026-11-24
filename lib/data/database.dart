import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables/user_profile_table.dart';
import 'tables/exercises_table.dart';
import 'tables/equipment_table.dart';
import 'tables/routines_table.dart';
import 'tables/routine_exercises_table.dart';
import 'tables/workout_sessions_table.dart';
import 'tables/session_sets_table.dart';
import 'tables/stretch_sequences_table.dart';
import 'tables/assessments_table.dart';
import 'daos/user_profile_dao.dart';
import 'daos/exercise_dao.dart';
import 'daos/equipment_dao.dart';
import 'daos/routine_dao.dart';
import 'daos/session_dao.dart';
import 'daos/stretch_dao.dart';
import 'daos/assessment_dao.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    UserProfileTable,
    ExercisesTable,
    EquipmentTable,
    RoutinesTable,
    RoutineExercisesTable,
    WorkoutSessionsTable,
    SessionSetsTable,
    StretchSequencesTable,
    StretchSequenceItemsTable,
    AssessmentsTable,
  ],
  daos: [
    UserProfileDao,
    ExerciseDao,
    EquipmentDao,
    RoutineDao,
    SessionDao,
    StretchDao,
    AssessmentDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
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
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'workout.db'));
    return NativeDatabase.createInBackground(file);
  });
}
