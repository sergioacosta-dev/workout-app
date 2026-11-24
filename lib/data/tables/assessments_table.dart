import 'package:drift/drift.dart';

/// One row per attempt of the "Find your starting level" ladder. `settled`
/// marks the attempt where the ladder stopped; the latest settled row is the
/// user's starting level.
class AssessmentsTable extends Table {
  @override
  String get tableName => 'assessments';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get level => integer()();
  IntColumn get rating => integer()();
  BoolColumn get settled => boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().withDefault(currentDateAndTime)();
}
