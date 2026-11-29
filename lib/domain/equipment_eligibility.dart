import 'equipment_needs.dart';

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
