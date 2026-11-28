import 'package:drift/drift.dart';

/// A workout place and the equipment there (`OwnedEquipment` JSON).
class PlacesTable extends Table {
  @override
  String get tableName => 'places';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get equipment => text()();

  /// Highest is the last used place. A counter, not a time: Drift stores
  /// times in whole seconds, which would tie.
  IntColumn get lastUsed => integer().withDefault(const Constant(0))();
}
