import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../domain/owned_equipment.dart';
import '../../providers/database_provider.dart';
import '../../providers/place_providers.dart';
import '../../widgets/equipment_picker.dart';
import 'places_screen.dart';

/// One place's equipment, saved on every change.
class PlaceEditorScreen extends ConsumerWidget {
  const PlaceEditorScreen({super.key, required this.placeId});

  final int placeId;

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    PlacesTableData place,
  ) async {
    final name = await askPlaceName(
      context,
      title: 'Rename place',
      action: 'Save',
      initial: place.name,
    );
    if (name == null || !context.mounted) return;
    final dao = ref.read(databaseProvider).placeDao;
    await tryPlaceChange(context, () => dao.renamePlace(placeId, name));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(placesProvider);
    final place = places.value?.where((p) => p.id == placeId).firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(place?.name ?? 'Place'),
        actions: [
          if (place != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Rename',
              onPressed: () => _rename(context, ref, place),
            ),
        ],
      ),
      body: place != null
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: EquipmentPicker(
                // The picker reads `initial` once, so it owns the state here.
                key: ValueKey(placeId),
                initial: OwnedEquipment.decode(place.equipment),
                onChanged: (next) {
                  final dao = ref.read(databaseProvider).placeDao;
                  tryPlaceChange(
                    context,
                    () => dao.updateEquipment(placeId, next),
                  );
                },
              ),
            )
          : Center(
              child: places.isLoading
                  ? const CircularProgressIndicator()
                  : Text(
                      places.hasError
                          ? 'Could not load places.'
                          : 'Place not found',
                    ),
            ),
    );
  }
}
