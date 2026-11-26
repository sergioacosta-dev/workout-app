import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import 'database_provider.dart';

/// Every exercise, for the library screens.
final libraryExercisesProvider = FutureProvider<List<ExercisesTableData>>((
  ref,
) async {
  try {
    return await ref.watch(databaseProvider).exerciseDao.getAllExercises();
  } catch (e, st) {
    debugPrint('libraryExercisesProvider failed: $e\n$st');
    rethrow;
  }
});
