import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_equipment.dart';

const _presets = [
  'Dumbbells', 'Barbell', 'Bench', 'Kettlebell', 'Resistance Bands',
  'Pull-up Bar', 'Yoga Mat', 'Medicine Ball', 'Jump Rope',
  'Chair', 'Sturdy Table', 'Doorframe',
];

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<List<String>> names() async =>
      (await db.equipmentDao.getAllEquipment()).map((e) => e.name).toList();

  test('adds missing presets to a non-empty table', () async {
    await db
        .into(db.equipmentTable)
        .insert(EquipmentTableCompanion.insert(name: 'Dumbbells'));
    await seedEquipment(db);
    expect(await names(), containsAll(_presets));
  });

  test('does not duplicate a custom item with a preset name', () async {
    await db.equipmentDao.addCustomEquipment('chair');
    await seedEquipment(db);
    await seedEquipment(db);
    final chairs =
        (await names()).where((n) => n.toLowerCase() == 'chair').toList();
    expect(chairs, hasLength(1));
  });

  test('is idempotent', () async {
    await seedEquipment(db);
    await seedEquipment(db);
    expect((await names()).length, _presets.length);
  });
}
