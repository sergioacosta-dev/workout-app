import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/profile_equipment.dart';
import 'package:workout_app/domain/profile_questions.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test('saves and retrieves user profile', () async {
    await db.userProfileDao.saveProfile(
      goal: 'Build muscle',
      why: 'Aesthetic',
      level: 'Beginner',
      equipment: 'Dumbbells',
      stylePref: 'Weightlifting',
      timePref: '30 min',
    );
    final profile = await db.userProfileDao.getProfile();
    expect(profile?.goal, 'Build muscle');
    expect(profile?.why, 'Aesthetic');
    expect(profile?.level, 'Beginner');
  });

  test('returns null when no profile saved', () async {
    final profile = await db.userProfileDao.getProfile();
    expect(profile, isNull);
  });

  test('overwrites existing profile on save', () async {
    await db.userProfileDao.saveProfile(
      goal: 'Build muscle',
      why: 'Aesthetic',
      level: 'Beginner',
      equipment: 'Dumbbells',
      stylePref: 'Weightlifting',
      timePref: '30 min',
    );
    await db.userProfileDao.saveProfile(
      goal: 'Lose weight',
      why: 'General health',
      level: 'Intermediate',
      equipment: 'None',
      stylePref: 'Cardio',
      timePref: '45 min',
    );
    final profile = await db.userProfileDao.getProfile();
    expect(profile?.goal, 'Lose weight');
  });

  test('saveProfile persists encoded equipment and it decodes back', () async {
    await db.userProfileDao.saveProfile(
      goal: 'Stay active',
      why: 'General health',
      level: 'Beginner',
      equipment: encodeEquipment({'Yoga Mat': 1, 'Jump Rope': 1}),
      stylePref: 'Mixed',
      timePref: '30 min',
    );
    final profile = await db.userProfileDao.getProfile();
    expect(decodeEquipment(profile!.equipment), {'Yoga Mat': 1, 'Jump Rope': 1});
  });

  Future<void> saveBase() => db.userProfileDao.saveProfile(
    goal: 'Stay active',
    why: 'General health',
    level: 'Beginner',
    equipment: 'legacy',
    stylePref: 'Mixed',
    timePref: '30 min',
  );

  test('updateAnswer changes only that column', () async {
    await saveBase();
    final before = (await db.userProfileDao.getProfile())!;
    await db.userProfileDao.updateAnswer(ProfileQuestion.why, 'Aesthetic');
    final after = (await db.userProfileDao.getProfile())!;
    expect(after, before.copyWith(why: 'Aesthetic'));
  });

  test('updateAnswer maps every question to its column', () async {
    await saveBase();
    for (final q in ProfileQuestion.values) {
      await db.userProfileDao.updateAnswer(q, 'v-${q.name}');
    }
    final p = (await db.userProfileDao.getProfile())!;
    expect(
      [p.goal, p.why, p.level, p.stylePref, p.timePref, p.equipment],
      ['v-goal', 'v-why', 'v-level', 'v-style', 'v-time', 'legacy'],
    );
  });
}
