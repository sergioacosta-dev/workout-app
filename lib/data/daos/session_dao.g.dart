// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_dao.dart';

// ignore_for_file: type=lint
mixin _$SessionDaoMixin on DatabaseAccessor<AppDatabase> {
  $PlacesTableTable get placesTable => attachedDatabase.placesTable;
  $RoutinesTableTable get routinesTable => attachedDatabase.routinesTable;
  $WorkoutSessionsTableTable get workoutSessionsTable =>
      attachedDatabase.workoutSessionsTable;
  $ExercisesTableTable get exercisesTable => attachedDatabase.exercisesTable;
  $SessionSetsTableTable get sessionSetsTable =>
      attachedDatabase.sessionSetsTable;
  SessionDaoManager get managers => SessionDaoManager(this);
}

class SessionDaoManager {
  final _$SessionDaoMixin _db;
  SessionDaoManager(this._db);
  $$PlacesTableTableTableManager get placesTable =>
      $$PlacesTableTableTableManager(_db.attachedDatabase, _db.placesTable);
  $$RoutinesTableTableTableManager get routinesTable =>
      $$RoutinesTableTableTableManager(_db.attachedDatabase, _db.routinesTable);
  $$WorkoutSessionsTableTableTableManager get workoutSessionsTable =>
      $$WorkoutSessionsTableTableTableManager(
        _db.attachedDatabase,
        _db.workoutSessionsTable,
      );
  $$ExercisesTableTableTableManager get exercisesTable =>
      $$ExercisesTableTableTableManager(
        _db.attachedDatabase,
        _db.exercisesTable,
      );
  $$SessionSetsTableTableTableManager get sessionSetsTable =>
      $$SessionSetsTableTableTableManager(
        _db.attachedDatabase,
        _db.sessionSetsTable,
      );
}
