import '../data/database.dart';

/// Cardio machines: one steady effort rather than short intervals.
const kCardioMachines = {
  'treadmill',
  'exercise bike',
  'elliptical',
  'rowing machine',
  'stair climber',
};

/// A machine session lasts this long per cardio slot it replaces.
const kMachineSecondsPerSlot = 240;

bool isCardioMachine(ExercisesTableData e) =>
    e.role == 'cardio' && kCardioMachines.contains(primaryEquipment(e.equipment));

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
  ...kCardioMachines,
  'jump rope',
  'battle ropes',
  'assisted pull-up machine',
  'foam roller',
  'suspension straps',
  'ab wheel',
  'stability ball',
};

/// Bodyweight moves on gear whose other moves (step-ups, rows) can be loaded.
const _noWeightMoves = {'Box Jump', 'Table Incline Push-Up'};

/// Whether the workout screen offers a weight box. Timed dumbbell moves
/// (carries) take one; other holds don't.
bool takesWeight({
  required String equipment,
  required bool isHold,
  String? name,
}) {
  if (_noWeightMoves.contains(name)) return false;
  final primary = primaryEquipment(equipment);
  if (primary == 'none') return false;
  if (primary == 'dumbbells') return true;
  return !isHold && !_noWeightBox.contains(primary);
}
