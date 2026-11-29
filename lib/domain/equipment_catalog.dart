import 'dart:math';

import 'equipment_needs.dart';
import 'owned_equipment.dart';

const _dumbbells = 'Dumbbells';

/// Every item the app offers, grouped as the picker shows them. Exercises
/// refer to these names (any case), so renaming one means retagging them.
const List<(String, List<String>)> kEquipmentGroups = [
  (
    'Free weights',
    [
      _dumbbells,
      'Barbell',
      'EZ Curl Bar',
      'Trap Bar',
      'Kettlebell',
      'Medicine Ball',
    ],
  ),
  (
    'Racks and benches',
    [
      'Squat Rack',
      'Bench',
      'Incline Bench',
      'Preacher Bench',
      'Back Extension Bench',
      'Pull-up Bar',
      'Dip Station',
    ],
  ),
  (
    'Cables and machines',
    [
      'Cable Machine',
      'Smith Machine',
      'Leg Press',
      'Hack Squat Machine',
      'Leg Extension Machine',
      'Leg Curl Machine',
      'Hip Abductor Machine',
      'Hip Adductor Machine',
      'Calf Raise Machine',
      'Lat Pulldown Machine',
      'Seated Row Machine',
      'Chest Press Machine',
      'Shoulder Press Machine',
      'Pec Deck',
      'Assisted Pull-up Machine',
    ],
  ),
  (
    'Cardio',
    [
      'Treadmill',
      'Exercise Bike',
      'Elliptical',
      'Rowing Machine',
      'Stair Climber',
      'Jump Rope',
    ],
  ),
  (
    'Other gear',
    [
      'Suspension Straps',
      'Plyo Box',
      'Battle Ropes',
      'Ab Wheel',
      'Foam Roller',
      'Stability Ball',
      'Resistance Bands',
      'Yoga Mat',
      'Chair',
      'Sturdy Table',
      'Doorframe',
    ],
  ),
];

/// Household items a gym is not assumed to offer.
const kNotInFullGym = {'Chair', 'Sturdy Table', 'Doorframe'};

final List<String> _allNames = [
  for (final (_, items) in kEquipmentGroups) ...items,
];

/// [owned] plus a standard gym. Only ever adds: nothing is lowered or removed.
/// Dumbbells without entered weights count as pairs.
OwnedEquipment withFullGym(OwnedEquipment owned) {
  final counts = Map.of(owned.counts);
  for (final name in _allNames) {
    if (kNotInFullGym.contains(name) || name == _dumbbells) continue;
    counts.putIfAbsent(name, () => 1);
  }
  if (!owned.hasDumbbellWeights) {
    counts[_dumbbells] = max(counts[_dumbbells] ?? 0, 2);
  }
  return owned.copyWith(counts: counts);
}

/// Drops typed names that are not built-in items; ones that match (ignoring
/// case and outer spaces) take the built-in spelling.
OwnedEquipment cleanedEquipment(OwnedEquipment owned) {
  final byLower = {for (final n in _allNames) n.toLowerCase(): n};
  final counts = <String, int>{};
  for (final e in owned.counts.entries) {
    final name = byLower[e.key.trim().toLowerCase()];
    if (name != null) counts[name] = max(counts[name] ?? 0, e.value);
  }
  return owned.copyWith(counts: counts);
}

/// The gear some exercises need, in catalog order: what a saved workout shows.
String equipmentSummary(Iterable<String> needsTexts) {
  final needed = {for (final text in needsTexts) ...equipmentNeeds(text)};
  final names = [
    for (final n in _allNames)
      if (needed.contains(n.toLowerCase())) n,
  ];
  return names.isEmpty ? 'No equipment' : names.join(', ');
}
