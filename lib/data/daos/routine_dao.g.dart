// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_dao.dart';

// ignore_for_file: type=lint
mixin _$RoutineDaoMixin on DatabaseAccessor<AppDatabase> {
  $PlacesTableTable get placesTable => attachedDatabase.placesTable;
  $RoutinesTableTable get routinesTable => attachedDatabase.routinesTable;
  $ExercisesTableTable get exercisesTable => attachedDatabase.exercisesTable;
  $RoutineExercisesTableTable get routineExercisesTable =>
      attachedDatabase.routineExercisesTable;
  $WorkoutSessionsTableTable get workoutSessionsTable =>
      attachedDatabase.workoutSessionsTable;
  $SessionSetsTableTable get sessionSetsTable =>
      attachedDatabase.sessionSetsTable;
  RoutineDaoManager get managers => RoutineDaoManager(this);
}

class RoutineDaoManager {
  final _$RoutineDaoMixin _db;
  RoutineDaoManager(this._db);
  $$PlacesTableTableTableManager get placesTable =>
      $$PlacesTableTableTableManager(_db.attachedDatabase, _db.placesTable);
  $$RoutinesTableTableTableManager get routinesTable =>
      $$RoutinesTableTableTableManager(_db.attachedDatabase, _db.routinesTable);
  $$ExercisesTableTableTableManager get exercisesTable =>
      $$ExercisesTableTableTableManager(
        _db.attachedDatabase,
        _db.exercisesTable,
      );
  $$RoutineExercisesTableTableTableManager get routineExercisesTable =>
      $$RoutineExercisesTableTableTableManager(
        _db.attachedDatabase,
        _db.routineExercisesTable,
      );
  $$WorkoutSessionsTableTableTableManager get workoutSessionsTable =>
      $$WorkoutSessionsTableTableTableManager(
        _db.attachedDatabase,
        _db.workoutSessionsTable,
      );
  $$SessionSetsTableTableTableManager get sessionSetsTable =>
      $$SessionSetsTableTableTableManager(
        _db.attachedDatabase,
        _db.sessionSetsTable,
      );
}
