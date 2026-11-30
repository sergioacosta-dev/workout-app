import 'package:drift/drift.dart';
import '../../domain/profile_questions.dart';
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

  /// Writes one answer and leaves every other column alone. The table holds a
  /// single row, so no filter is needed.
  Future<void> updateAnswer(ProfileQuestion question, String value) {
    final v = Value(value);
    return update(userProfileTable).write(switch (question) {
      ProfileQuestion.goal => UserProfileTableCompanion(goal: v),
      ProfileQuestion.why => UserProfileTableCompanion(why: v),
      ProfileQuestion.level => UserProfileTableCompanion(level: v),
      ProfileQuestion.style => UserProfileTableCompanion(stylePref: v),
      ProfileQuestion.time => UserProfileTableCompanion(timePref: v),
    });
  }
}
