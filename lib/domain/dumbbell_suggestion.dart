import 'weight_units.dart';

/// Tolerance when matching a logged weight to an owned one (kilograms).
const double kWeightMatchTolerance = 0.25;

class DumbbellSuggestion {
  const DumbbellSuggestion({required this.weightKg, required this.isPair});
  final double weightKg;
  final bool isPair;
}

/// Which dumbbell to use for an exercise needing [requiredQty] of them, from
/// the owned weights ([ownedKg]: kilograms -> count). Conservative by design:
/// the lightest eligible weight the first time; afterwards the weight used
/// last time, moving up one owned step only after the top of the rep range
/// was reached. Never an unowned weight or a pair that is not owned; null
/// when nothing qualifies.
DumbbellSuggestion? suggestDumbbell({
  required Map<double, int> ownedKg,
  required int requiredQty,
  double? lastWeightKg,
  bool lastReachedTop = false,
}) {
  final eligible = [
    for (final e in ownedKg.entries)
      if (e.value >= requiredQty) e.key,
  ]..sort();
  if (eligible.isEmpty) return null;

  int? matched;
  if (lastWeightKg != null && lastWeightKg.isFinite) {
    for (var i = 0; i < eligible.length; i++) {
      if ((eligible[i] - lastWeightKg).abs() <= kWeightMatchTolerance) {
        matched = i;
        break;
      }
    }
  }
  var pick = matched ?? 0;
  if (matched != null && lastReachedTop && pick < eligible.length - 1) pick++;
  return DumbbellSuggestion(
    weightKg: eligible[pick],
    isPair: requiredQty >= 2,
  );
}

/// "USE THE 25 lb" for a single, "USE THE 10 lb PAIR" for a pair.
String dumbbellInstruction(DumbbellSuggestion s, WeightUnit unit) =>
    'USE THE ${formatWeight(s.weightKg, unit)}${s.isPair ? ' PAIR' : ''}';

/// True only when every logged set reached the target plus two. False without
/// a target, without sets, or with any missing rep count.
bool reachedTop(List<int?> setReps, int? targetReps) {
  if (targetReps == null || setReps.isEmpty) return false;
  return setReps.every((r) => r != null && r >= targetReps + 2);
}
