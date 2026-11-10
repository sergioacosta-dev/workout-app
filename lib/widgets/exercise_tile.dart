import 'package:flutter/material.dart';
import '../data/database.dart';

class ExerciseTile extends StatelessWidget {
  final ExercisesTableData exercise;
  final VoidCallback? onEdit;
  final Future<void> Function()? onDelete;
  const ExerciseTile({
    super.key,
    required this.exercise,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tile = Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(exercise.name),
        subtitle: Text(exercise.muscleGroups.replaceAll(',', ' · ')),
        onTap: onEdit,
        leading: CircleAvatar(
          backgroundColor: scheme.secondaryContainer,
          foregroundColor: scheme.onSecondaryContainer,
          child: Text(exercise.style[0].toUpperCase()),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (exercise.isHold)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Chip(
                  label: Text(
                    'Hold',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                tooltip: 'Edit exercise',
                onPressed: onEdit,
              ),
          ],
        ),
      ),
    );

    if (onDelete == null) return tile;

    return Dismissible(
      key: ValueKey('exercise-${exercise.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: Theme.of(context).colorScheme.error,
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onError,
        ),
      ),
      confirmDismiss: (_) async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete exercise?'),
            content: Text('"${exercise.name}" will be permanently deleted.'),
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
        if (confirmed != true) return false;
        // Delete runs here (not in onDismissed) so a still-in-use exercise
        // (FK constraint from a routine/logged set) can fail without leaving
        // the tile visually gone but present in the DB.
        try {
          await onDelete!();
          return true;
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  '"${exercise.name}" is used in a routine or workout history and can\'t be deleted.',
                ),
              ),
            );
          }
          return false;
        }
      },
      child: tile,
    );
  }
}
