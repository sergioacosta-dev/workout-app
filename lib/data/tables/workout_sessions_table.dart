import 'package:drift/drift.dart';
import 'routines_table.dart';

class WorkoutSessionsTable extends Table {
  @override
  String get tableName => 'workout_sessions';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(RoutinesTable, #id)();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
}
