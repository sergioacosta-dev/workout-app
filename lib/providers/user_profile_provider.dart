import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/database.dart';
import 'database_provider.dart';

final userProfileProvider =
    StreamProvider<UserProfileTableData?>((ref) {
  final db = ref.watch(databaseProvider);
  return db.userProfileDao.watchProfile();
});

final hasCompletedOnboardingProvider = Provider<AsyncValue<bool>>((ref) {
  return ref.watch(userProfileProvider).whenData((profile) => profile != null);
});
