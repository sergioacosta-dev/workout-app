import 'package:drift/drift.dart';
import '../database.dart';
import '../tables/user_profile_table.dart';

part 'user_profile_dao.g.dart';

@DriftAccessor(tables: [UserProfileTable])
class UserProfileDao extends DatabaseAccessor<AppDatabase>
    with _$UserProfileDaoMixin {
  UserProfileDao(super.db);

  Future<UserProfileTableData?> getProfile() =>
      select(userProfileTable).getSingleOrNull();

  Stream<UserProfileTableData?> watchProfile() =>
      select(userProfileTable).watchSingleOrNull();

  Future<void> saveProfile({
    required String goal,
    required String why,
    required String level,
    required String equipment,
    required String stylePref,
    required String timePref,
  }) =>
      transaction(() async {
        await delete(userProfileTable).go();
        await into(userProfileTable).insert(UserProfileTableCompanion.insert(
          goal: goal,
          why: why,
          level: level,
          equipment: equipment,
          stylePref: stylePref,
          timePref: timePref,
        ));
      });
}
