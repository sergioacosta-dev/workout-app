import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/domain/dumbbell_suggestion.dart';
import 'package:workout_app/domain/weight_units.dart';

void main() {
  // The owner's inventory: a pair of 10 lb, single 25 lb and single 35 lb.
  final owned = {4.54: 2, 11.34: 1, 15.88: 1};

  test('two-handed first time: the lightest pair', () {
    final s = suggestDumbbell(ownedKg: owned, requiredQty: 2)!;
    expect(s.weightKg, 4.54);
    expect(s.isPair, isTrue);
  });

  test('one-sided first time: lightest eligible, not the heavy single', () {
    final s = suggestDumbbell(ownedKg: owned, requiredQty: 1)!;
    expect(s.weightKg, 4.54);
    expect(s.isPair, isFalse);
  });

  test('two-handed with only singles: no suggestion', () {
    expect(
      suggestDumbbell(ownedKg: {11.34: 1, 15.88: 1}, requiredQty: 2),
      isNull,
    );
  });

  test('no dumbbell weights owned: no suggestion', () {
    expect(suggestDumbbell(ownedKg: {}, requiredQty: 1), isNull);
  });

  test('repeats the last weight when the top of the range was not reached', () {
    final s = suggestDumbbell(
      ownedKg: owned,
      requiredQty: 1,
      lastWeightKg: 11.34,
    )!;
    expect(s.weightKg, 11.34);
  });

  test('one owned step up after reaching the top, never two', () {
    final s = suggestDumbbell(
      ownedKg: owned,
      requiredQty: 1,
      lastWeightKg: 4.54,
      lastReachedTop: true,
    )!;
    expect(s.weightKg, 11.34);
  });

  test('already at the heaviest eligible weight stays there', () {
    final s = suggestDumbbell(
      ownedKg: owned,
      requiredQty: 1,
      lastWeightKg: 15.88,
      lastReachedTop: true,
    )!;
    expect(s.weightKg, 15.88);
  });

  test('a last weight is matched within 0.25 kg', () {
    final s = suggestDumbbell(
      ownedKg: owned,
      requiredQty: 1,
      lastWeightKg: toKg(25, WeightUnit.lb),
    )!;
    expect(s.weightKg, 11.34);
  });

  test('a last weight that is not owned falls back to the lightest', () {
    final s = suggestDumbbell(
      ownedKg: owned,
      requiredQty: 1,
      lastWeightKg: 6.8,
      lastReachedTop: true,
    )!;
    expect(s.weightKg, 4.54);
  });

  test('a last weight owned only as a single is not eligible for a pair', () {
    final s = suggestDumbbell(
      ownedKg: owned,
      requiredQty: 2,
      lastWeightKg: 11.34,
    )!;
    expect(s.weightKg, 4.54);
  });

  test('instruction wording follows pair vs single and the unit', () {
    expect(
      dumbbellInstruction(
        const DumbbellSuggestion(weightKg: 11.34, isPair: false),
        WeightUnit.lb,
      ),
      'USE THE 25 lb',
    );
    expect(
      dumbbellInstruction(
        const DumbbellSuggestion(weightKg: 4.54, isPair: true),
        WeightUnit.lb,
      ),
      'USE THE 10 lb PAIR',
    );
    expect(
      dumbbellInstruction(
        const DumbbellSuggestion(weightKg: 4.54, isPair: true),
        WeightUnit.kg,
      ),
      'USE THE 4.5 kg PAIR',
    );
  });

  group('reachedTop', () {
    test('true only when every set is at least target + 2', () {
      expect(reachedTop([12, 12, 12], 10), isTrue);
      expect(reachedTop([12, 11, 12], 10), isFalse);
    });
    test('false without a target, without sets, or with a missing rep count',
        () {
      expect(reachedTop([12, 12], null), isFalse);
      expect(reachedTop([], 10), isFalse);
      expect(reachedTop([12, null], 10), isFalse);
    });
  });
}
