import '../data/database.dart';
import 'equipment_needs.dart';

/// The lightest dumbbell worth carrying: a little under 30 lb a hand for two,
/// and under 60 lb for one.
const kCarryMinKg = {"Farmer's Carry": 13.5, 'Suitcase Carry': 27.0};

/// Extra entries in the available map: for each carry, the most dumbbells owned
/// at one weight that is heavy enough. Absent when no weights were entered.
String carryKey(String exercise) => '$_carryPrefix$exercise';
bool isCarryKey(String key) => key.startsWith(_carryPrefix);
const _carryPrefix = 'carry:';

/// [isEligible] for an exercise, plus a heavy-enough weight for the carries.
bool canDo(ExercisesTableData e, Map<String, int> available) =>
    isEligible(
      exerciseEquipment: e.equipment,
      requiredQty: e.requiredQty,
      available: available,
    ) &&
    (available[carryKey(e.name)] ?? e.requiredQty) >= e.requiredQty;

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
