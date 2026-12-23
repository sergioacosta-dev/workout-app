import 'package:drift/drift.dart';

/// One time through a workout plan. The active run has no [endedAt].
class PlanRunsTable extends Table {
  @override
  String get tableName => 'plan_runs';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get planKey => text()();
  DateTimeColumn get startedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get endedAt => dateTime().nullable()();

  /// A PlanMode name. Runs from before modes are casual.
  TextColumn get mode => text().withDefault(const Constant('casual'))();
}
