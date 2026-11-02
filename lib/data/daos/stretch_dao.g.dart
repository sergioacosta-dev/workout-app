// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stretch_dao.dart';

// ignore_for_file: type=lint
mixin _$StretchDaoMixin on DatabaseAccessor<AppDatabase> {
  $StretchSequencesTableTable get stretchSequencesTable =>
      attachedDatabase.stretchSequencesTable;
  $StretchSequenceItemsTableTable get stretchSequenceItemsTable =>
      attachedDatabase.stretchSequenceItemsTable;
  StretchDaoManager get managers => StretchDaoManager(this);
}

class StretchDaoManager {
  final _$StretchDaoMixin _db;
  StretchDaoManager(this._db);
  $$StretchSequencesTableTableTableManager get stretchSequencesTable =>
      $$StretchSequencesTableTableTableManager(
        _db.attachedDatabase,
        _db.stretchSequencesTable,
      );
  $$StretchSequenceItemsTableTableTableManager get stretchSequenceItemsTable =>
      $$StretchSequenceItemsTableTableTableManager(
        _db.attachedDatabase,
        _db.stretchSequenceItemsTable,
      );
}
