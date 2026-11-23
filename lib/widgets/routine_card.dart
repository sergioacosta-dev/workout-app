import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/database.dart';
import '../theme/app_theme.dart';
import 'cyber_panel.dart';
import 'difficulty_badge.dart';

class RoutineCard extends StatelessWidget {
  final RoutinesTableData routine;
  final VoidCallback? onDelete;
  final VoidCallback? onDuplicate;
  final VoidCallback? onEdit;
  const RoutineCard({
    super.key,
    required this.routine,
    this.onDelete,
    this.onDuplicate,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final mono = Theme.of(context).textTheme.bodySmall?.copyWith(
        fontFamily: AppTheme.mono, color: muted);
    final card = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () => context.push('/workout/${routine.id}'),
        child: CyberPanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(routine.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold)),
                ),
                DifficultyBadge(level: routine.level),
                if (onEdit != null)
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    tooltip: 'Edit routine',
                    onPressed: onEdit,
                  ),
                if (onDuplicate != null)
                  IconButton(
                    icon: const Icon(Icons.copy_outlined, size: 20),
                    tooltip: 'Duplicate as custom routine',
                    onPressed: onDuplicate,
                  ),
              ]),
              const SizedBox(height: 6),
              Text(routine.description,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Row(children: [
                Icon(Icons.schedule, size: 14, color: muted),
                const SizedBox(width: 4),
                Text('${routine.estimatedMinutes} min', style: mono),
                const SizedBox(width: 12),
                Icon(Icons.fitness_center, size: 14, color: muted),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(routine.equipment,
                      style: mono,
                      overflow: TextOverflow.ellipsis),
                ),
              ]),
            ],
          ),
        ),
      ),
    );

    if (onDelete == null) return card;

    return Dismissible(
      key: ValueKey('routine-${routine.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        color: Theme.of(context).colorScheme.error,
        child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.onError),
      ),
      confirmDismiss: (_) => showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete routine?'),
          content: Text('"${routine.name}" and any logged workout history for it will be permanently deleted.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete')),
          ],
        ),
      ).then((confirmed) => confirmed ?? false),
      onDismissed: (_) => onDelete!(),
      child: card,
    );
  }
}
