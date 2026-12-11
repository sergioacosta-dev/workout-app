import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/daos/place_dao.dart';
import '../../data/database.dart';
import '../../domain/equipment_eligibility.dart';
import '../../domain/owned_equipment.dart';
import '../../providers/database_provider.dart';
import '../../providers/place_providers.dart';
import '../../widgets/cyber_panel.dart';

/// Asks for a place name; null when cancelled. Validation is the DAO's.
Future<String?> askPlaceName(
  BuildContext context, {
  required String title,
  required String action,
  String initial = '',
}) {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          onPressed: () => Navigator.pop(dialogContext, controller.text),
          child: Text(action),
        ),
      ],
    ),
  );
}

/// Runs a place change, showing a refused name or a failure in a snackbar.
/// False when it did not happen.
Future<bool> tryPlaceChange(
  BuildContext context,
  Future<void> Function() change,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await change();
    return true;
  } on PlaceNameError catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message)));
  } catch (e, st) {
    debugPrint('Place change failed: $e\n$st');
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not save. Please try again.')),
    );
  }
  return false;
}

class PlacesScreen extends StatelessWidget {
  const PlacesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Places')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: const [PlacesList()],
    ),
  );
}

/// Every place with edit, delete and add. Shared with the profile page.
class PlacesList extends ConsumerWidget {
  const PlacesList({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final name = await askPlaceName(context, title: 'New place', action: 'Add');
    if (name == null || !context.mounted) return;
    final dao = ref.read(databaseProvider).placeDao;
    int? id;
    await tryPlaceChange(context, () async => id = await dao.createPlace(name));
    if (id != null && context.mounted) context.push('/places/$id');
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    PlacesTableData place,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${place.name}?'),
        content: const Text('Its equipment list will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final dao = ref.read(databaseProvider).placeDao;
    await tryPlaceChange(context, () => dao.deletePlace(place.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(placesProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Could not load places: $e')),
          data: (places) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final place in places) ...[
                CyberPanel(
                  padding: const EdgeInsets.only(left: 12),
                  onTap: () => context.push('/places/${place.id}'),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                place.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                _summary(place),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete ${place.name}',
                        onPressed: places.length > 1
                            ? () => _delete(context, ref, place)
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                onPressed: () => _add(context, ref),
                icon: const Icon(Icons.add),
                label: const Text('Add place'),
              ),
            ],
          ),
        );
  }

  String _summary(PlacesTableData place) {
    final names = OwnedEquipment.decode(
      place.equipment,
    ).eligibilityCounts.keys.where((k) => k != kHeavyDumbbells);
    return names.isEmpty ? 'Bodyweight only' : names.join(', ');
  }
}
