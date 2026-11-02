import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/data/seed/preset_equipment.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await seedEquipment(db);
  });

  tearDown(() => db.close());

  test('seed loads the preset catalog', () async {
    final all = await db.equipmentDao.getAllEquipment();
    expect(all.length, greaterThanOrEqualTo(8));
    expect(all.every((e) => e.isPreset), isTrue);
  });

  test('addCustomEquipment inserts a new row', () async {
    final id = await db.equipmentDao.addCustomEquipment('Sandbag');
    final all = await db.equipmentDao.getAllEquipment();
    expect(all.any((e) => e.id == id && e.name == 'Sandbag' && !e.isPreset),
        isTrue);
  });

  test('addCustomEquipment reuses an existing name case-insensitively',
      () async {
    final firstId = await db.equipmentDao.addCustomEquipment('Sandbag');
    final secondId = await db.equipmentDao.addCustomEquipment('sandbag');
    expect(secondId, equals(firstId));
    final all = await db.equipmentDao.getAllEquipment();
    expect(all.where((e) => e.name.toLowerCase() == 'sandbag').length,
        equals(1));
  });

  test('addCustomEquipment matches a preset name case-insensitively', () async {
    final id = await db.equipmentDao.addCustomEquipment('dumbbells');
    final all = await db.equipmentDao.getAllEquipment();
    final match = all.firstWhere((e) => e.id == id);
    expect(match.name, equals('Dumbbells'));
    expect(match.isPreset, isTrue);
  });
}
