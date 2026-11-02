import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/exercises_table.dart';

part 'exercise_dao.g.dart';

@DriftAccessor(tables: [ExercisesTable])
class ExerciseDao extends DatabaseAccessor<AppDatabase>
    with _$ExerciseDaoMixin {
  ExerciseDao(super.db);

  Future<List<ExercisesTableData>> getAllExercises() =>
      select(exercisesTable).get();

  Future<List<ExercisesTableData>> getByStyle(String style) =>
      (select(exercisesTable)..where((e) => e.style.equals(style))).get();

  Future<List<ExercisesTableData>> getByEquipment(String equipment) =>
      (select(exercisesTable)
            ..where((e) => e.equipment.equals(equipment)))
          .get();

  Future<List<ExercisesTableData>> search(String query) {
    final safe = query.replaceAll('%', '').replaceAll('_', '');
    return (select(exercisesTable)
          ..where((e) => e.name.like('%$safe%')))
        .get();
  }

  Future<int> insertExercise(ExercisesTableCompanion exercise) =>
      into(exercisesTable).insert(exercise);

  Future<bool> updateExercise(Insertable<ExercisesTableData> exercise) =>
      update(exercisesTable).replace(exercise);

  /// Throws if the exercise is still used by a routine or logged workout set.
  Future<void> deleteExercise(int id) =>
      (delete(exercisesTable)..where((e) => e.id.equals(id))).go();
}
