import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database.dart';
import '../data/seed/preset_equipment.dart';
import '../data/seed/preset_exercises.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final seedProvider = FutureProvider<void>((ref) async {
  final db = ref.read(databaseProvider);
  await seedEquipment(db);
  await seedExercises(db);
});
