import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/equipment_catalog.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/domain/weight_units.dart';

void main() {
  final names = [for (final (_, items) in kEquipmentGroups) ...items];

  test('45 unique items; Full gym ticks all but the three home ones', () {
    expect(names, hasLength(45));
    expect(names.map((n) => n.toLowerCase()).toSet(), hasLength(45));
    final full = withFullGym(const OwnedEquipment());
    expect(full.counts, hasLength(42));
    for (final home in ['Chair', 'Sturdy Table', 'Doorframe']) {
      expect(full.counts.containsKey(home), isFalse, reason: home);
    }
    expect(full.counts['Dumbbells'], 2); // pairs without entered weights
  });

  test('Full gym never lowers or removes anything', () {
    final full = withFullGym(
      const OwnedEquipment(counts: {'Chair': 1, 'Barbell': 3, 'Dumbbells': 1}),
    );
    expect(full.counts['Barbell'], 3);
    expect(full.counts['Chair'], 1);
    expect(full.counts['Dumbbells'], 2);
    final weighted = withFullGym(
      OwnedEquipment(dumbbellsKg: {4.54: 1}, unit: WeightUnit.kg),
    );
    expect(weighted.dumbbellsKg, {4.54: 1});
    expect(weighted.unit, WeightUnit.kg);
    expect(weighted.counts.containsKey('Dumbbells'), isFalse);
  });

  final typed = OwnedEquipment(
    counts: {' squat rack ': 1, 'TREADMILL': 1, 'Sandbag': 2, 'Yoga Mat': 1},
    dumbbellsKg: {10.0: 2},
    unit: WeightUnit.kg,
  );

  test('typed names matching built-ins are renamed, the rest dropped', () {
    final owned = cleanedEquipment(typed);
    expect(owned.counts, {'Squat Rack': 1, 'Treadmill': 1, 'Yoga Mat': 1});
    expect(owned.dumbbellsKg, {10.0: 2});
    expect(owned.unit, WeightUnit.kg);
    expect(cleanedEquipment(owned).encode(), owned.encode());
  });

  test('two spellings of one item keep the larger count', () {
    expect(
      cleanedEquipment(
        const OwnedEquipment(counts: {'bench': 3, 'Bench': 1}),
      ).counts,
      {'Bench': 3},
    );
  });

  test('the cleanup fixes every place and is safe to repeat', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final home = await db.placeDao.createPlace('Home');
    final gym = await db.placeDao.createPlace('Gym');
    for (final id in [home, gym]) {
      await (db.update(db.placesTable)..where((p) => p.id.equals(id))).write(
        PlacesTableCompanion(
          equipment: Value(typed.encode()),
        ),
      );
    }
    await db.placeDao.cleanEquipmentNames();
    await db.placeDao.cleanEquipmentNames();
    for (final p in await db.placeDao.getPlaces()) {
      expect(p.equipment, cleanedEquipment(typed).encode(), reason: p.name);
    }
  });

  test('a summary lists the needed gear in catalog order', () {
    expect(
      equipmentSummary(['dumbbells+bench', 'none', 'bench']),
      'Dumbbells, Bench',
    );
    expect(
      equipmentSummary(['squat rack', 'barbell+squat rack']),
      'Barbell, Squat Rack',
    );
    expect(equipmentSummary(['none']), 'No equipment');
  });
}
