import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/domain/weight_units.dart';

void main() {
  test('legacy integer dumbbells mean weights unknown', () {
    final o = OwnedEquipment.decode('{"Dumbbells":2}');
    expect(o.counts, {'Dumbbells': 2});
    expect(o.hasDumbbellWeights, isFalse);
    expect(o.eligibilityCounts['Dumbbells'], 2);
  });

  test('owner inventory: a pair of 10 lb plus single 25 and 35', () {
    final o = OwnedEquipment(dumbbellsKg: {4.54: 2, 11.34: 1, 15.88: 1});
    expect(o.hasDumbbellWeights, isTrue);
    expect(o.eligibilityCounts['Dumbbells'], 2);
  });

  test('only singles means at most one dumbbell at a weight', () {
    final o = OwnedEquipment(dumbbellsKg: {11.34: 1, 15.88: 1});
    expect(o.eligibilityCounts['Dumbbells'], 1);
  });

  test('encode then decode keeps weights, counts and unit', () {
    final o = OwnedEquipment(
      counts: {'Yoga Mat': 1},
      dumbbellsKg: {4.54: 2, 11.34: 1},
      unit: WeightUnit.kg,
    );
    final back = OwnedEquipment.decode(o.encode());
    expect(back.counts, {'Yoga Mat': 1});
    expect(back.dumbbellsKg, {4.54: 2, 11.34: 1});
    expect(back.unit, WeightUnit.kg);
  });

  test('weights win over a legacy dumbbell count on encode', () {
    final o = OwnedEquipment(
      counts: {'Dumbbells': 3},
      dumbbellsKg: {4.54: 2},
    );
    final back = OwnedEquipment.decode(o.encode());
    expect(back.counts.containsKey('Dumbbells'), isFalse);
    expect(back.dumbbellsKg, {4.54: 2});
  });

  test('unit defaults to lb and is never treated as equipment', () {
    final o = OwnedEquipment.decode('{"Yoga Mat":1}');
    expect(o.unit, WeightUnit.lb);
    expect(OwnedEquipment.decode('{"_unit":"kg"}').counts, isEmpty);
    expect(OwnedEquipment.decode('{"_unit":"kg"}').unit, WeightUnit.kg);
  });

  for (final raw in ['None', '', 'garbage', '[]', '{', 'null']) {
    test('malformed or legacy input "$raw" decodes to empty', () {
      final o = OwnedEquipment.decode(raw);
      expect(o.counts, isEmpty);
      expect(o.dumbbellsKg, isEmpty);
    });
  }

  test('bad dumbbell values and counts are dropped', () {
    expect(OwnedEquipment.decode('{"Dumbbells":"abc"}').counts, isEmpty);
    final o = OwnedEquipment.decode(
      '{"Dumbbells":{"4.54":2,"x":1,"-3":1,"0":1,"9.07":0,"11.34":"a"},"Mat":0}',
    );
    expect(o.dumbbellsKg, {4.54: 2});
    expect(o.counts, isEmpty);
  });
}
