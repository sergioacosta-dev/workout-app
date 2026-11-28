import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/data/daos/place_dao.dart';
import 'package:workout_app/data/database.dart';
import 'package:workout_app/domain/owned_equipment.dart';
import 'package:workout_app/domain/weight_units.dart';

void main() {
  late AppDatabase db;
  late PlaceDao dao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = db.placeDao;
  });
  tearDown(() => db.close());

  Future<String?> current() async => currentOf(await dao.getPlaces())?.name;
  Matcher nameError(String message) => throwsA(
    isA<PlaceNameError>().having((e) => e.message, 'message', message),
  );

  test('names are trimmed, 1-30 characters and unique ignoring case', () async {
    final gym = await dao.createPlace('  Gym ');
    expect((await dao.placeFor(gym))!.name, 'Gym');
    await expectLater(dao.createPlace(''), nameError('Enter a name'));
    await expectLater(dao.createPlace('   '), nameError('Enter a name'));
    await expectLater(
      dao.createPlace('a' * 31),
      nameError('Use 30 characters or fewer'),
    );
    for (final taken in ['gym', ' GYM ']) {
      await expectLater(
        dao.createPlace(taken),
        nameError('You already have a place with that name'),
      );
    }
    await dao.createPlace('a' * 30);
    await dao.renamePlace(gym, 'GYM'); // its own name, new case
    expect((await dao.placeFor(gym))!.name, 'GYM');
    final park = await dao.createPlace('Park');
    await expectLater(
      dao.renamePlace(park, ' gym '),
      nameError('You already have a place with that name'),
    );
    expect((await dao.getPlaces()).length, 3);
  });

  test('the only place cannot be deleted', () async {
    final home = await dao.createPlace('Home');
    expect(await dao.deletePlace(home), isFalse);
    expect((await dao.getPlaces()).single.id, home);
  });

  test('current follows markUsed and falls back after delete', () async {
    expect(await current(), isNull);
    await dao.createPlace('Home');
    final gym = await dao.createPlace('Gym');
    final park = await dao.createPlace('Park');
    expect(await current(), 'Home'); // nothing used yet: the first one
    await dao.markUsed(gym);
    await dao.markUsed(park);
    expect(await current(), 'Park');
    expect(await dao.deletePlace(park), isTrue);
    expect(await current(), 'Gym');
  });

  test('placeFor falls back to current for null or a deleted id', () async {
    final home = await dao.createPlace('Home');
    final gym = await dao.createPlace('Gym');
    await dao.markUsed(gym);
    expect((await dao.placeFor(home))!.id, home);
    expect((await dao.placeFor(null))!.id, gym);
    expect((await dao.placeFor(999))!.id, gym);
  });

  test('the unit applies to every place, equipment stays separate', () async {
    final home = await dao.createPlace('Home');
    final gym = await dao.createPlace('Gym');
    await dao.updateEquipment(
      home,
      const OwnedEquipment(counts: {'Yoga Mat': 1}),
    );
    await dao.updateEquipment(
      gym,
      OwnedEquipment(dumbbellsKg: {10.0: 2}, unit: WeightUnit.kg),
    );
    final h = OwnedEquipment.decode((await dao.placeFor(home))!.equipment);
    final g = OwnedEquipment.decode((await dao.placeFor(gym))!.equipment);
    expect((h.unit, g.unit), (WeightUnit.kg, WeightUnit.kg));
    expect(h.counts, {'Yoga Mat': 1});
    expect(h.dumbbellsKg, isEmpty);
    expect(g.dumbbellsKg, {10.0: 2});
  });

  test('a new place inherits the unit and starts empty', () async {
    final home = await dao.createPlace('Home');
    await dao.updateEquipment(
      home,
      const OwnedEquipment(counts: {'Yoga Mat': 1}, unit: WeightUnit.kg),
    );
    final gym = await dao.createPlace('Gym');
    final owned = OwnedEquipment.decode((await dao.placeFor(gym))!.equipment);
    expect(owned.eligibilityCounts, isEmpty);
    expect(owned.unit, WeightUnit.kg);
  });

  test('saveHome never adds a second Home', () async {
    await dao.saveHome(const OwnedEquipment(counts: {'Yoga Mat': 1}));
    await dao.saveHome(const OwnedEquipment(counts: {'Jump Rope': 1}));
    final home = (await dao.getPlaces()).single;
    expect(home.name, 'Home');
    expect(OwnedEquipment.decode(home.equipment).counts, {'Jump Rope': 1});
  });

  test('saveHome updates the one named Home, else the first place', () async {
    final first = await dao.createPlace('Flat');
    await dao.saveHome(const OwnedEquipment(counts: {'Yoga Mat': 1}));
    expect((await dao.getPlaces()).single.id, first);
    final home = await dao.createPlace('home');
    await dao.saveHome(const OwnedEquipment(counts: {'Jump Rope': 1}));
    expect((await dao.getPlaces()).length, 2);
    expect(
      OwnedEquipment.decode((await dao.placeFor(home))!.equipment).counts,
      {'Jump Rope': 1},
    );
  });
}
