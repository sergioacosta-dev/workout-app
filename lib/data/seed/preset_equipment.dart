import '../database.dart';
import '../tables/equipment_table.dart';

const _presetEquipment = [
  'Dumbbells',
  'Barbell',
  'Bench',
  'Kettlebell',
  'Resistance Bands',
  'Pull-up Bar',
  'Yoga Mat',
  'Medicine Ball',
  'Jump Rope',
];

Future<void> seedEquipment(AppDatabase db) async {
  final existing = await db.equipmentDao.getAllEquipment();
  if (existing.isNotEmpty) return;

  for (final name in _presetEquipment) {
    await db
        .into(db.equipmentTable)
        .insert(EquipmentTableCompanion.insert(name: name));
  }
}
