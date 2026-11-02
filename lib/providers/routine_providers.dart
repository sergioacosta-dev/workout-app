import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database_provider.dart';
import '../data/database.dart';

final myRoutinesProvider = FutureProvider<List<RoutinesTableData>>((ref) async {
  final db = ref.watch(databaseProvider);
  final all = await db.routineDao.getAllRoutines();
  return all.where((r) => r.source == 'custom').toList();
});
