import 'package:drift/drift.dart';
import 'places_table.dart';

class RoutinesTable extends Table {
  @override
  String get tableName => 'routines';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get source => text()(); // 'custom' | 'plan' | 'assessment' | 'deleted'
  TextColumn get style => text()();
  TextColumn get goal => text()();
  TextColumn get level => text()();
  TextColumn get equipment => text()();
  IntColumn get estimatedMinutes => integer()();
  IntColumn get placeId => integer().nullable().references(
    PlacesTable,
    #id,
    onDelete: KeyAction.setNull,
  )();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Set when this workout is a day of a plan.
  IntColumn get planRunId => integer().nullable()();
  IntColumn get planStep => integer().nullable()();
}
