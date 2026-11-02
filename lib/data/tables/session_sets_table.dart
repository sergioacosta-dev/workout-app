import 'package:drift/drift.dart';
import 'workout_sessions_table.dart';
import 'exercises_table.dart';

class SessionSetsTable extends Table {
  @override
  String get tableName => 'session_sets';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(WorkoutSessionsTable, #id)();
  IntColumn get exerciseId => integer().references(ExercisesTable, #id)();
  IntColumn get setNumber => integer()();
  IntColumn get reps => integer().nullable()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get holdSec => integer().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
}
