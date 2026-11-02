import 'package:drift/drift.dart';

class EquipmentTable extends Table {
  @override
  String get tableName => 'equipment';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  BoolColumn get isPreset => boolean().withDefault(const Constant(true))();
}
