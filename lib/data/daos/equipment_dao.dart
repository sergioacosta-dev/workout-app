import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/equipment_table.dart';

part 'equipment_dao.g.dart';

@DriftAccessor(tables: [EquipmentTable])
class EquipmentDao extends DatabaseAccessor<AppDatabase>
    with _$EquipmentDaoMixin {
  EquipmentDao(super.db);

  Future<List<EquipmentTableData>> getAllEquipment() =>
      select(equipmentTable).get();

  /// Returns the id of an existing row whose name matches case-insensitively,
  /// otherwise inserts a custom (non-preset) row and returns its id.
  Future<int> addCustomEquipment(String name) async {
    final lower = name.toLowerCase();
    final existing = await getAllEquipment();
    for (final row in existing) {
      if (row.name.toLowerCase() == lower) return row.id;
    }
    return into(equipmentTable).insert(
      EquipmentTableCompanion.insert(name: name, isPreset: const Value(false)),
    );
  }
}
