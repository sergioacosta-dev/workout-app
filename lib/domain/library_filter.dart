import '../data/database.dart';
import 'equipment_eligibility.dart';

/// "back, biceps" -> [back, biceps].
List<String> splitMuscles(String csv) => [
  for (final part in csv.split(','))
    if (part.trim().isNotEmpty) part.trim(),
];

List<String> muscleOptions(List<ExercisesTableData> all) =>
    {for (final e in all) ...splitMuscles(e.muscleGroups)}.toList()..sort();

/// Library list. A null [available] means no equipment filter.
List<ExercisesTableData> filterExercises(
  List<ExercisesTableData> all, {
  String query = '',
  String? muscle,
  String? role,
  Map<String, int>? available,
}) {
  final needle = query.trim().toLowerCase();
  final result = [
    for (final e in all)
      if (e.name.toLowerCase().contains(needle) &&
          (muscle == null || splitMuscles(e.muscleGroups).contains(muscle)) &&
          (role == null || e.role == role) &&
          (available == null ||
              isEligible(
                exerciseEquipment: e.equipment,
                requiredQty: e.requiredQty,
                available: available,
              )))
        e,
  ];
  return result
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
}
