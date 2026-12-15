import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/friendly_date.dart';
import '../../providers/database_provider.dart';
import '../../data/database.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';

@visibleForTesting
final historySessionsProvider =
    FutureProvider.autoDispose<List<WorkoutSessionsTableData>>((ref) {
      final db = ref.watch(databaseProvider);
      return db.sessionDao.getCompletedSessions();
    });

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(historySessionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: history.when(
        data: (sessions) {
          if (sessions.isEmpty) {
            return Center(
              child: Text(
                'No workouts logged yet.\nComplete a routine to see your history here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: context.look.labelFont,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: sessions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _HistoryRow(sessions[i]),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
      ),
    );
  }
}

/// One query pair per visible row (ListView.builder is lazy, so only on-screen
/// rows query).
class _HistoryRow extends ConsumerWidget {
  final WorkoutSessionsTableData session;
  const _HistoryRow(this.session);

  Future<(String, int)> _load(AppDatabase db) async {
    try {
      final routine = await db.routineDao.getRoutineById(session.routineId);
      final sets = await db.sessionDao.getSetsForSession(session.id);
      return (routine?.name ?? 'Workout', sets.length);
    } catch (e, st) {
      debugPrint('HistoryScreen._HistoryRow._load failed: $e\n$st');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = session;
    final minutes = s.completedAt?.difference(s.startedAt).inMinutes ?? 0;
    return FutureBuilder<(String, int)>(
      future: _load(ref.watch(databaseProvider)),
      builder: (_, snap) {
        final name = snap.data?.$1 ?? 'Workout';
        final sets = snap.data?.$2;
        return CyberPanel(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      [
                        friendlyDate(s.startedAt, DateTime.now()),
                        if (sets != null) '$sets sets',
                      ].join(' · '),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontFamily: context.look.labelFont,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${minutes}m',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: context.look.labelFont,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
