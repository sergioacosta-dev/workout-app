import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/profile_equipment.dart';

void main() {
  test('round-trips a map', () {
    final m = {'Yoga Mat': 1, 'Dumbbells': 2};
    expect(decodeEquipment(encodeEquipment(m)), m);
  });

  test("'None' decodes to {}", () => expect(decodeEquipment('None'), isEmpty));
  test('legacy plain string decodes to {}',
      () => expect(decodeEquipment('Dumbbells'), isEmpty));
  test('malformed json decodes to {}', () => expect(decodeEquipment('{'), isEmpty));
  test('empty string decodes to {}', () => expect(decodeEquipment(''), isEmpty));

  test('drops non-int and qty < 1 entries', () {
    expect(decodeEquipment('{"a":"x","b":0,"c":2}'), {'c': 2});
  });
}
