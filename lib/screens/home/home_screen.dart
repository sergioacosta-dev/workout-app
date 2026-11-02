import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/database_provider.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/routine_providers.dart';
import '../../widgets/routine_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  // Dismissible expects its item gone from the list by the time onDismissed
  // returns; ref.invalidate() only kicks off an async refetch, so without
  // this, the same-keyed Dismissible is still in the tree on the next frame
  // and Flutter's own assertion trips ("A dismissed Dismissible widget is
  // still part of the tree"). Hiding the id locally, synchronously, removes
  // it from the tree immediately; the provider refetch still runs in the
  // background and is the actual source of truth once it resolves.
  final _hiddenRoutineIds = <int>{};

  @override
  Widget build(BuildContext context) {
    final myRoutines = ref.watch(myRoutinesProvider);
    final profile = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () => context.push('/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'New Routine',
            onPressed: () => context.push('/generate'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          profile.when(
            data: (p) => p != null
                ? Text(
                    'For you: ${p.goal} · ${p.level}',
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'My Routines',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.push('/generate'),
                child: const Text('+ New'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          myRoutines.when(
            data: (routines) {
              final visible = routines
                  .where((r) => !_hiddenRoutineIds.contains(r.id))
                  .toList();
              return visible.isEmpty
                  ? const Text(
                      'No custom routines yet. Tap + New to create one.',
                    )
                  : Column(
                      children: visible
                          .map(
                            (r) => RoutineCard(
                              routine: r,
                              onDelete: () async {
                                setState(() => _hiddenRoutineIds.add(r.id));
                                await ref
                                    .read(databaseProvider)
                                    .routineDao
                                    .deleteRoutine(r.id);
                                ref.invalidate(myRoutinesProvider);
                              },
                            ),
                          )
                          .toList(),
                    );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
          ),
        ],
      ),
    );
  }
}
