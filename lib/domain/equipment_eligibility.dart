/// Whether an exercise can be performed with the user's available equipment.
/// Pure function; equipment names are matched case-insensitively.
bool isEligible({
  required String exerciseEquipment,
  required int requiredQty,
  required Map<String, int> available,
}) {
  final equipment = exerciseEquipment.toLowerCase();
  if (equipment == 'none') return true;

  final availableQty = <String, int>{
    for (final entry in available.entries) entry.key.toLowerCase(): entry.value,
  };
  final qty = availableQty[equipment];
  return qty != null && qty >= requiredQty;
}
