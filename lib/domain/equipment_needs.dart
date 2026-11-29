/// An exercise's equipment text lists everything it needs, joined by "+".
/// The first item is the one that gets loaded; "none" means nothing.
List<String> equipmentNeeds(String raw) => [
  for (final part in raw.toLowerCase().split('+'))
    if (part.trim().isNotEmpty && part.trim() != 'none') part.trim(),
];

/// The loaded item, or 'none'.
String primaryEquipment(String raw) => equipmentNeeds(raw).firstOrNull ?? 'none';

String equipmentLabel(String raw) {
  final needs = equipmentNeeds(raw);
  return needs.isEmpty ? 'No equipment' : 'Needs: ${needs.join(', ')}';
}

/// Gear with nothing to type a weight for. Assisted pull-ups are here because
/// there more weight means easier.
const _noWeightBox = {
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
};

/// Whether the workout screen offers a weight box. Timed dumbbell moves
/// (carries) take one; other holds don't.
bool takesWeight({required String equipment, required bool isHold}) {
  final primary = primaryEquipment(equipment);
  if (primary == 'none') return false;
  if (primary == 'dumbbells') return true;
  return !isHold && !_noWeightBox.contains(primary);
}
