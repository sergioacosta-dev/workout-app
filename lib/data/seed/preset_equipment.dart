import '../database.dart';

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
  'Chair',
  'Sturdy Table',
  'Doorframe',
];

Future<void> seedEquipment(AppDatabase db) async {
  final existing = (await db.equipmentDao.getAllEquipment())
      .map((e) => e.name.toLowerCase())
      .toSet();

  for (final name in _presetEquipment) {
    if (existing.contains(name.toLowerCase())) continue;
    await db
        .into(db.equipmentTable)
        .insert(EquipmentTableCompanion.insert(name: name));
  }
}
