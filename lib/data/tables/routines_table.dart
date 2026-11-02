import 'package:drift/drift.dart';

class RoutinesTable extends Table {
  @override
  String get tableName => 'routines';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text()();
  TextColumn get source => text()(); // 'preset' | 'custom'
  TextColumn get style => text()();
  TextColumn get goal => text()();
  TextColumn get level => text()();
  TextColumn get equipment => text()();
  IntColumn get estimatedMinutes => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
