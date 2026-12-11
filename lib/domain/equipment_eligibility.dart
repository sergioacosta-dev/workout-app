import '../data/database.dart';
import 'equipment_needs.dart';

/// Extra entry in the available map: the most dumbbells owned at one weight of
/// at least [kHeavyDumbbellKg]. Absent when no weights were entered.
const kHeavyDumbbells = 'Heavy dumbbells';

/// A little under 20 lb (9.07 kg).
const kHeavyDumbbellKg = 9.0;

/// Pointless with light weights.
const _needHeavy = {"Farmer's Carry", 'Suitcase Carry'};

/// [isEligible] for an exercise, plus a heavy-enough weight for the carries.
bool canDo(ExercisesTableData e, Map<String, int> available) =>
    isEligible(
      exerciseEquipment: e.equipment,
      requiredQty: e.requiredQty,
      available: available,
    ) &&
    (!_needHeavy.contains(e.name) ||
        (available[kHeavyDumbbells] ?? e.requiredQty) >= e.requiredQty);

/// Whether an exercise can be performed with the user's available equipment:
/// every item it needs must be there. [requiredQty] applies to the first one.
/// Pure function; equipment names are matched case-insensitively.
bool isEligible({
  required String exerciseEquipment,
  required int requiredQty,
  required Map<String, int> available,
}) {
  final needs = equipmentNeeds(exerciseEquipment);
  final availableQty = <String, int>{
    for (final entry in available.entries) entry.key.toLowerCase(): entry.value,
  };
  for (var i = 0; i < needs.length; i++) {
    if ((availableQty[needs[i]] ?? 0) < (i == 0 ? requiredQty : 1)) {
      return false;
    }
  }
  return true;
}
