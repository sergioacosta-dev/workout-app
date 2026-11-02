import 'package:drift/drift.dart';
import 'routines_table.dart';
import 'exercises_table.dart';

class RoutineExercisesTable extends Table {
  @override
  String get tableName => 'routine_exercises';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(RoutinesTable, #id)();
  IntColumn get exerciseId => integer().references(ExercisesTable, #id)();
  IntColumn get sets => integer().withDefault(const Constant(3))();
  IntColumn get reps => integer().nullable()();
  IntColumn get durationSec => integer().nullable()();
  IntColumn get restSec => integer().withDefault(const Constant(60))();
  IntColumn get sortOrder => integer()();
}
