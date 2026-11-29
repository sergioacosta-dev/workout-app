import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/equipment_needs.dart';
import 'package:workout_app/domain/rep_range.dart';
import 'package:workout_app/domain/session_formula.dart';
import 'package:workout_app/domain/session_generator.dart';
import 'package:workout_app/domain/stat_engine.dart';

ExercisesTableData _ex(int id, String name, String equipment,
        {String role = 'cardio'}) =>
    ExercisesTableData(
      id: id,
      name: name,
      muscleGroups: 'legs',
      equipment: equipment,
      style: 'cardio',
      instructions: '',
      isHold: false,
      isPreset: true,
      requiredQty: 1,
      role: role,
      tier: 'beginner',
    );

final _machine = _ex(1, 'Tread', 'treadmill');
final _plain = [for (var i = 2; i < 6; i++) _ex(i, 'Plain $i', 'none')];
final _press = _ex(9, 'Press', 'none', role: 'strength');
const _gear = {'Treadmill': 1};

SessionFill _fill(List<ExercisesTableData> pool, List<FormulaBlock> blocks,
        {int seed = 0}) =>
    fillFormula(
      pool: pool,
      formula: SessionFormula(blocks),
      availableEquipment: _gear,
      level: FitnessLevel.beginner,
      random: Random(seed),
    );

const _threeSlots = [
  FormulaBlock(SessionRole.cardio, 2),
  FormulaBlock(SessionRole.strength, 1),
  FormulaBlock(SessionRole.cardio, 1),
];

void main() {
  test('only cardio-role machine gear counts as a machine', () {
    expect(isCardioMachine(_machine), isTrue);
    expect(isCardioMachine(_plain.first), isFalse);
    expect(isCardioMachine(_ex(7, 'Walk lunge', 'treadmill', role: 'strength')),
        isFalse);
  });

  test('one machine replaces every cardio slot at 4 minutes each', () {
    final fill = _fill([_machine, _press], _threeSlots);
    final cardio =
        fill.exercises.where((g) => g.role == SessionRole.cardio).toList();
    expect(cardio.single.sets, 1);
    expect(cardio.single.durationSec, 720);
    expect(cardio.single.reps, isNull);
    expect(fill.unfilled, isEmpty);
    expect(fill.exercises.length, 2);
  });

  test('never two machines, and a machine is always the only cardio', () {
    final second = _ex(8, 'Bike', 'treadmill');
    var machineRuns = 0, plainRuns = 0;
    for (var seed = 0; seed < 50; seed++) {
      final cardio = _fill(
        [_machine, second, ..._plain, _press],
        _threeSlots,
        seed: seed,
      ).exercises.where((g) => g.role == SessionRole.cardio).toList();
      final machines =
          cardio.where((g) => isCardioMachine(g.exercise)).length;
      if (machines > 0) {
        machineRuns++;
        expect(cardio, hasLength(1), reason: 'seed $seed');
      } else {
        plainRuns++;
        expect(cardio, hasLength(3), reason: 'seed $seed');
      }
    }
    expect(machineRuns, greaterThan(0));
    // The +1 equipment bonus favours the machine but does not force it.
    expect(machineRuns + plainRuns, 50);
  });

  test('no cardio block means no machine', () {
    final fill = _fill(
      [_machine, _press],
      const [FormulaBlock(SessionRole.strength, 1)],
    );
    expect(fill.exercises.single.exercise.name, 'Press');
  });

  GeneratedExercise? swap(List<ExercisesTableData> pool, {int? seconds}) =>
      pickReplacement(
        pool: pool,
        excludeExerciseIds: const {},
        availableEquipment: _gear,
        role: SessionRole.cardio,
        level: FitnessLevel.beginner,
        machineSeconds: seconds,
      );

  test('swapping never brings in a machine for a normal exercise', () {
    expect(swap([_machine]), isNull);
    expect(swap([_machine, _plain.first])!.exercise.name, 'Plain 2');
  });

  test('a machine swapped for a machine keeps its length', () {
    final next = swap([_machine], seconds: 720)!;
    expect((next.sets, next.durationSec), (1, 720));
    final plain = swap([_plain.first], seconds: 720)!;
    expect((plain.sets, plain.durationSec), (2, 30));
  });

  test('durations read in minutes from two whole minutes up', () {
    expect(formatDuration(240), '4 min');
    expect(formatDuration(120), '2 min');
    expect(formatDuration(60), '60s');
    expect(formatDuration(150), '150s');
    expect(prescriptionText(1, null, 720), '1 x 12 min');
  });

  test('4 machine minutes score like one beginner cardio slot', () {
    double value(ExercisesTableData e, int seconds) =>
        setValue(SetRecord(exercise: e, at: DateTime(2026), holdSec: seconds));
    expect(value(_machine, 240), 20);
    expect(2 * value(_plain.first, 30), 20);
  });
}
