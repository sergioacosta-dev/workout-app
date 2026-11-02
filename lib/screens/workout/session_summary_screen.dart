import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../data/database.dart';

class SessionSummaryScreen extends ConsumerWidget {
  final int sessionId;
  const SessionSummaryScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    return FutureBuilder(
      future: Future.wait([
        db.sessionDao.getSession(sessionId),
        db.sessionDao.getSetsForSession(sessionId),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        final session = snapshot.data![0] as WorkoutSessionsTableData?;
        final sets = snapshot.data![1] as List<SessionSetsTableData>;
        final duration =
            session?.completedAt != null && session?.startedAt != null
            ? session!.completedAt!.difference(session.startedAt)
            : Duration.zero;

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(Icons.check_circle, size: 80, color: Colors.green),
                  const SizedBox(height: 16),
                  const Text(
                    'Workout Complete!',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Duration: ${duration.inMinutes}m ${duration.inSeconds % 60}s',
                  ),
                  Text('Sets completed: ${sets.length}'),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Back to Home'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
