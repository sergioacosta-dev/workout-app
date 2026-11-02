import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/database_provider.dart';
import '../../data/database.dart';

final _historyProvider = FutureProvider<List<WorkoutSessionsTableData>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.sessionDao.getCompletedSessions();
});

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(_historyProvider);
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: history.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return const Center(
              child: Text(
                'No workouts logged yet.\nComplete a routine to see your history here.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: sessions.length,
            itemBuilder: (_, i) {
              final s = sessions[i];
              final duration = s.completedAt != null
                  ? s.completedAt!.difference(s.startedAt)
                  : Duration.zero;
              return FutureBuilder<RoutinesTableData?>(
                future: db.routineDao.getRoutineById(s.routineId),
                builder: (_, snap) => Card(
                  child: ListTile(
                    title: Text(snap.data?.name ?? 'Workout'),
                    subtitle: Text(_formatDate(s.startedAt)),
                    trailing: Text('${duration.inMinutes}m'),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('$e'),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0)
      return 'Today ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    if (diff.inDays == 1) return 'Yesterday';
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }
}
