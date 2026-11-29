import 'package:drift/drift.dart';

import '../../domain/equipment_catalog.dart';
import '../../domain/owned_equipment.dart';
import '../database.dart';
import '../tables/places_table.dart';

part 'place_dao.g.dart';

const kHomePlaceName = 'Home';
const kMaxPlaceNameLength = 30;

/// A refused place name; [message] is shown to the user.
class PlaceNameError implements Exception {
  const PlaceNameError(this.message);
  final String message;

  @override
  String toString() => 'PlaceNameError: $message';
}

/// The last used place (a tie goes to the oldest), or null with no places.
PlacesTableData? currentOf(List<PlacesTableData> places) {
  PlacesTableData? best;
  for (final p in places) {
    if (best == null ||
        p.lastUsed > best.lastUsed ||
        (p.lastUsed == best.lastUsed && p.id < best.id)) {
      best = p;
    }
  }
  return best;
}

@DriftAccessor(tables: [PlacesTable])
class PlaceDao extends DatabaseAccessor<AppDatabase> with _$PlaceDaoMixin {
  PlaceDao(super.db);

  SimpleSelectStatement<$PlacesTableTable, PlacesTableData> get _ordered =>
      select(placesTable)..orderBy([(p) => OrderingTerm.asc(p.id)]);

  Future<List<PlacesTableData>> getPlaces() => _ordered.get();
  Stream<List<PlacesTableData>> watchPlaces() => _ordered.watch();

  /// The place [id], or the current one when it is null or gone.
  Future<PlacesTableData?> placeFor(int? id) async {
    final places = await getPlaces();
    for (final p in places) {
      if (p.id == id) return p;
    }
    return currentOf(places);
  }

  Future<int> createPlace(String name) => transaction(() async {
    final places = await getPlaces();
    final unit = currentOf(places);
    return into(placesTable).insert(
      PlacesTableCompanion.insert(
        name: _validName(name, places),
        equipment: unit == null
            ? const OwnedEquipment().encode()
            : OwnedEquipment(
                unit: OwnedEquipment.decode(unit.equipment).unit,
              ).encode(),
      ),
    );
  });

  Future<void> renamePlace(int id, String name) => transaction(() async {
    final valid = _validName(name, await getPlaces(), ownId: id);
    await _write(id, PlacesTableCompanion(name: Value(valid)));
  });

  /// Saves one place's equipment. lb/kg is a single setting, so the unit is
  /// copied into every other place.
  Future<void> updateEquipment(int id, OwnedEquipment owned) =>
      transaction(() async {
        for (final p in await getPlaces()) {
          final next = p.id == id
              ? owned
              : OwnedEquipment.decode(p.equipment).copyWith(unit: owned.unit);
          await _write(
            p.id,
            PlacesTableCompanion(equipment: Value(next.encode())),
          );
        }
      });

  Future<void> markUsed(int id) => transaction(() async {
    final top = currentOf(await getPlaces())?.lastUsed ?? 0;
    await _write(id, PlacesTableCompanion(lastUsed: Value(top + 1)));
  });

  /// False, changing nothing, when [id] is the only place.
  Future<bool> deletePlace(int id) => transaction(() async {
    if ((await getPlaces()).length <= 1) return false;
    await (delete(placesTable)..where((p) => p.id.equals(id))).go();
    return true;
  });

  /// Onboarding's equipment: creates "Home" once, otherwise updates the place
  /// of that name (or the oldest).
  Future<void> saveHome(OwnedEquipment owned) => transaction(() async {
    final places = await getPlaces();
    if (places.isEmpty) {
      await into(placesTable).insert(
        PlacesTableCompanion.insert(
          name: kHomePlaceName,
          equipment: owned.encode(),
        ),
      );
      return;
    }
    final home = places.firstWhere(
      (p) => p.name.toLowerCase() == kHomePlaceName.toLowerCase(),
      orElse: () => places.first,
    );
    await updateEquipment(home.id, owned);
  });

  /// Runs on every launch: turns typed equipment names into built-in items
  /// and removes the rest. Writes only places that change.
  Future<void> cleanEquipmentNames() => transaction(() async {
    for (final p in await getPlaces()) {
      final next = cleanedEquipment(
        OwnedEquipment.decode(p.equipment),
      ).encode();
      if (next != p.equipment) {
        await _write(p.id, PlacesTableCompanion(equipment: Value(next)));
      }
    }
  });

  Future<void> _write(int id, PlacesTableCompanion values) =>
      (update(placesTable)..where((p) => p.id.equals(id))).write(values);

  String _validName(String raw, List<PlacesTableData> places, {int? ownId}) {
    final name = raw.trim();
    if (name.isEmpty) throw const PlaceNameError('Enter a name');
    if (name.length > kMaxPlaceNameLength) {
      throw const PlaceNameError('Use 30 characters or fewer');
    }
    final lower = name.toLowerCase();
    if (places.any((p) => p.id != ownId && p.name.toLowerCase() == lower)) {
      throw const PlaceNameError('You already have a place with that name');
    }
    return name;
  }
}
