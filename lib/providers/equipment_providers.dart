import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database_provider.dart';
import '../data/database.dart';

final equipmentListProvider = FutureProvider<List<EquipmentTableData>>((ref) async {
  await ref.watch(seedProvider.future);
  final db = ref.watch(databaseProvider);
  return db.equipmentDao.getAllEquipment();
});
