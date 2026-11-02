// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equipment_dao.dart';

// ignore_for_file: type=lint
mixin _$EquipmentDaoMixin on DatabaseAccessor<AppDatabase> {
  $EquipmentTableTable get equipmentTable => attachedDatabase.equipmentTable;
  EquipmentDaoManager get managers => EquipmentDaoManager(this);
}

class EquipmentDaoManager {
  final _$EquipmentDaoMixin _db;
  EquipmentDaoManager(this._db);
  $$EquipmentTableTableTableManager get equipmentTable =>
      $$EquipmentTableTableTableManager(
        _db.attachedDatabase,
        _db.equipmentTable,
      );
}
