import 'package:drift/drift.dart';

class StretchSequencesTable extends Table {
  @override
  String get tableName => 'stretch_sequences';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class StretchSequenceItemsTable extends Table {
  @override
  String get tableName => 'stretch_sequence_items';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get sequenceId =>
      integer().references(StretchSequencesTable, #id)();
  TextColumn get name => text()();
  IntColumn get holdSec => integer()();
  IntColumn get sortOrder => integer()();
}
