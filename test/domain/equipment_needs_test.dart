import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/equipment_eligibility.dart';
import 'package:workout_app/domain/equipment_needs.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/domain/practice_plan.dart';

void main() {
  test('needs are split on +, lower-cased; none means nothing', () {
    expect(
      equipmentNeeds('Barbell+bench+squat rack'),
      ['barbell', 'bench', 'squat rack'],
    );
    expect(equipmentNeeds('none'), isEmpty);
    expect(equipmentNeeds(''), isEmpty);
    expect(primaryEquipment('dumbbells+bench'), 'dumbbells');
    expect(primaryEquipment('none'), 'none');
    expect(equipmentLabel('dumbbells+bench'), 'Needs: dumbbells, bench');
    expect(equipmentLabel('none'), 'No equipment');
  });

  bool ok(String needs, Map<String, int> available, {int qty = 1}) => isEligible(
    exerciseEquipment: needs,
    requiredQty: qty,
    available: available,
  );

  test('every listed item must be there', () {
    expect(ok('barbell+bench', {'Barbell': 1}), isFalse);
    expect(ok('barbell+bench', {'Bench': 1}), isFalse);
    expect(ok('barbell+bench', {'Barbell': 1, 'Bench': 1}), isTrue);
  });

  test('the quantity applies to the first item only', () {
    expect(ok('dumbbells+bench', {'Dumbbells': 2, 'Bench': 1}, qty: 2), isTrue);
    expect(ok('dumbbells+bench', {'Dumbbells': 1, 'Bench': 2}, qty: 2), isFalse);
  });

  test('weight box is decided by equipment', () {
    bool box(String e, {bool hold = false}) =>
        takesWeight(equipment: e, isHold: hold);
    expect(box('none'), isFalse);
    expect(box('pull-up bar'), isTrue);
    expect(box('medicine ball'), isTrue); // Medicine Ball Slam (cardio)
    expect(box('barbell+bench+squat rack'), isTrue);
    expect(box('barbell', hold: true), isFalse);
    expect(box('dumbbells+bench', hold: true), isTrue); // carries
    for (final e in [
      'jump rope',
      'treadmill',
      'exercise bike',
      'elliptical',
      'rowing machine',
      'stair climber',
      'battle ropes',
      'assisted pull-up machine',
      'foam roller',
      'suspension straps',
      'ab wheel',
      'stability ball',
    ]) {
      expect(box(e), isFalse, reason: e);
    }
  });

  String? advice(String e, {OwnedEquipment owned = const OwnedEquipment()}) =>
      weightAdvice(equipment: e, requiredQty: 1, owned: owned);

  test('advice follows the first item', () {
    expect(
      advice(
        'dumbbells+incline bench',
        owned: OwnedEquipment(dumbbellsKg: {4.54: 1}),
      ),
      'Use your 10 lb dumbbell, or no weight.',
    );
    expect(advice('barbell+squat rack'), 'Use the lightest load, or an empty bar.');
    expect(advice('trap bar'), 'Use the lightest load, or an empty bar.');
    expect(advice('ez curl bar+preacher bench'),
        'Use the lightest load, or an empty bar.');
    for (final machine in ['cable machine', 'leg press', 'pec deck']) {
      expect(advice(machine), 'Start with the lightest setting.');
    }
    expect(advice('assisted pull-up machine'),
        'Start with plenty of assistance.');
    expect(advice('treadmill'), isNull);
  });

  test('box jump and table push-up get no weight box, step-ups do', () {
    bool box(String name, String e) =>
        takesWeight(equipment: e, isHold: false, name: name);
    expect(box('Box Jump', 'plyo box'), isFalse);
    expect(box('Table Incline Push-Up', 'sturdy table'), isFalse);
    expect(box('Plyo Box Step-Up', 'plyo box'), isTrue);
  });
}
