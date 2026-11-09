import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/movement_pattern.dart';

ExercisesTableData _ex(String muscles) => ExercisesTableData(
      id: 1,
      name: 'x',
      muscleGroups: muscles,
      equipment: 'none',
      style: 'weightlifting',
      instructions: '',
      isHold: false,
      isPreset: true,
      requiredQty: 1,
      role: 'strength',
      tier: 'beginner',
      progressesTo: null,
    );

void main() {
  const cases = {
    'chest,triceps': MovementPattern.push,
    'shoulders': MovementPattern.push,
    'back,biceps': MovementPattern.pull,
    'biceps': MovementPattern.pull,
    'quads,glutes': MovementPattern.legs,
    'hamstrings': MovementPattern.legs,
    'calves': MovementPattern.legs,
    'core': MovementPattern.other,
    ' Chest ': MovementPattern.push,
    '': MovementPattern.other,
  };
  cases.forEach((muscles, expected) {
    test("'$muscles' is ${expected.name}", () {
      expect(patternOf(_ex(muscles)), expected);
    });
  });
}
