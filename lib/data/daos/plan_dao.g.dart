// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_dao.dart';

// ignore_for_file: type=lint
mixin _$PlanDaoMixin on DatabaseAccessor<AppDatabase> {
  $PlanRunsTableTable get planRunsTable => attachedDatabase.planRunsTable;
  $PlacesTableTable get placesTable => attachedDatabase.placesTable;
  $RoutinesTableTable get routinesTable => attachedDatabase.routinesTable;
  $WorkoutSessionsTableTable get workoutSessionsTable =>
      attachedDatabase.workoutSessionsTable;
  PlanDaoManager get managers => PlanDaoManager(this);
}

class PlanDaoManager {
  final _$PlanDaoMixin _db;
  PlanDaoManager(this._db);
  $$PlanRunsTableTableTableManager get planRunsTable =>
      $$PlanRunsTableTableTableManager(_db.attachedDatabase, _db.planRunsTable);
  $$PlacesTableTableTableManager get placesTable =>
      $$PlacesTableTableTableManager(_db.attachedDatabase, _db.placesTable);
  $$RoutinesTableTableTableManager get routinesTable =>
      $$RoutinesTableTableTableManager(_db.attachedDatabase, _db.routinesTable);
  $$WorkoutSessionsTableTableTableManager get workoutSessionsTable =>
      $$WorkoutSessionsTableTableTableManager(
        _db.attachedDatabase,
        _db.workoutSessionsTable,
      );
}
