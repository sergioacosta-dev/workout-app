// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'assessment_dao.dart';

// ignore_for_file: type=lint
mixin _$AssessmentDaoMixin on DatabaseAccessor<AppDatabase> {
  $AssessmentsTableTable get assessmentsTable =>
      attachedDatabase.assessmentsTable;
  AssessmentDaoManager get managers => AssessmentDaoManager(this);
}

class AssessmentDaoManager {
  final _$AssessmentDaoMixin _db;
  AssessmentDaoManager(this._db);
  $$AssessmentsTableTableTableManager get assessmentsTable =>
      $$AssessmentsTableTableTableManager(
        _db.attachedDatabase,
        _db.assessmentsTable,
      );
}
