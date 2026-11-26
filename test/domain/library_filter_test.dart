import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/library_filter.dart';

ExercisesTableData ex(
  String name, {
  String muscles = 'core',
  String equipment = 'none',
  String role = 'strength',
  int qty = 1,
}) => ExercisesTableData(
  id: name.hashCode,
  name: name,
  muscleGroups: muscles,
  equipment: equipment,
  style: 'weightlifting',
  instructions: 'x',
  isHold: false,
  isPreset: true,
  role: role,
  tier: 'beginner',
  requiredQty: qty,
);

void main() {
  final all = [
    ex('squat', muscles: 'quads, hamstrings'),
    ex('Dumbbell Row', muscles: 'back,biceps', equipment: 'dumbbells'),
    ex('Bench Press', muscles: 'chest', equipment: 'dumbbells', qty: 2),
    ex('Cobra', muscles: 'back', role: 'mobility'),
  ];
  List<String> names(Iterable<ExercisesTableData> r) => [
    for (final e in r) e.name,
  ];

  test('sorts by name ignoring case', () {
    expect(names(filterExercises(all)), [
      'Bench Press',
      'Cobra',
      'Dumbbell Row',
      'squat',
    ]);
  });

  test('query is trimmed and case-insensitive', () {
    expect(names(filterExercises(all, query: '  ROW ')), ['Dumbbell Row']);
  });

  test('muscle matches whole entries only', () {
    expect(names(filterExercises(all, muscle: 'back')), [
      'Cobra',
      'Dumbbell Row',
    ]);
    expect(filterExercises(all, muscle: 'ham'), isEmpty);
    expect(names(filterExercises(all, muscle: 'hamstrings')), ['squat']);
  });

  test('filters combine', () {
    expect(names(filterExercises(all, muscle: 'back', role: 'mobility')), [
      'Cobra',
    ]);
  });

  test('equipment filter', () {
    expect(names(filterExercises(all, available: {})), ['Cobra', 'squat']);
    expect(names(filterExercises(all, available: {'Dumbbells': 1})), [
      'Cobra',
      'Dumbbell Row',
      'squat',
    ]);
  });

  test('muscle options are distinct, trimmed and sorted', () {
    expect(muscleOptions(all), [
      'back',
      'biceps',
      'chest',
      'hamstrings',
      'quads',
    ]);
    expect(splitMuscles(' a, ,b '), ['a', 'b']);
  });
}
