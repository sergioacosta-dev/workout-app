import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/database.dart';
import '../../domain/library_filter.dart';
import '../../domain/owned_equipment.dart';
import '../../providers/library_providers.dart';
import '../../providers/place_providers.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';
import '../../widgets/difficulty_badge.dart';

const _roles = ['warmup', 'cardio', 'strength', 'core', 'mobility'];

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _search = TextEditingController();
  String? _muscle;
  String? _role;
  bool _onlyMine = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Also turns the equipment switch off, or the list could stay empty.
  void _clear() => setState(() {
    _search.clear();
    _muscle = null;
    _role = null;
    _onlyMine = false;
  });

  @override
  Widget build(BuildContext context) {
    final exercises = ref.watch(libraryExercisesProvider);
    final place = ref.watch(currentPlaceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: exercises.when(
        data: (all) => place.isLoading
            ? const Center(child: CircularProgressIndicator())
            : _list(all, place.value),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Couldn't load exercises."),
              TextButton(
                onPressed: () => ref.invalidate(libraryExercisesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _list(List<ExercisesTableData> all, PlacesTableData? place) {
    final owned = OwnedEquipment.decode(
      place?.equipment ?? '',
    ).eligibilityCounts;
    final shown = filterExercises(
      all,
      query: _search.text,
      muscle: _muscle,
      role: _role,
      available: _onlyMine ? owned : null,
    );
    // One scroll view for filters and rows, so a short screen with the
    // keyboard open cannot overflow.
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          sliver: SliverToBoxAdapter(child: _filters(all, place?.name)),
        ),
        if (shown.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Text('No exercises match.'),
                  TextButton(
                    onPressed: _clear,
                    child: const Text('Clear filters'),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverList.separated(
              itemCount: shown.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _ExerciseRow(shown[i]),
            ),
          ),
      ],
    );
  }

  Widget _filters(List<ExercisesTableData> all, String? placeName) => Column(
    children: [
      TextField(
        key: const ValueKey('library-search'),
        controller: _search,
        decoration: const InputDecoration(
          hintText: 'Search exercises',
          prefixIcon: Icon(Icons.search),
        ),
        onChanged: (_) => setState(() {}),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: _Filter(
              key: const ValueKey('library-muscle'),
              allLabel: 'All muscles',
              value: _muscle,
              options: muscleOptions(all),
              onChanged: (v) => setState(() => _muscle = v),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _Filter(
              key: const ValueKey('library-type'),
              allLabel: 'All types',
              value: _role,
              options: _roles,
              onChanged: (v) => setState(() => _role = v),
            ),
          ),
        ],
      ),
      SwitchListTile(
        key: const ValueKey('library-only-mine'),
        contentPadding: EdgeInsets.zero,
        title: const Text('Only what I can do'),
        subtitle: _onlyMine && placeName != null
            ? Text('Showing: $placeName')
            : null,
        value: _onlyMine,
        onChanged: (v) => setState(() => _onlyMine = v),
      ),
    ],
  );
}

class _Filter extends StatelessWidget {
  const _Filter({
    super.key,
    required this.allLabel,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String allLabel;
  final String? value;
  final List<String> options;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButton<String?>(
    isExpanded: true,
    value: value,
    onChanged: onChanged,
    items: [
      for (final option in <String?>[null, ...options])
        DropdownMenuItem(
          value: option,
          child: Text(option ?? allLabel, overflow: TextOverflow.ellipsis),
        ),
    ],
  );
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow(this.exercise);

  final ExercisesTableData exercise;

  @override
  Widget build(BuildContext context) => CyberPanel(
    key: ValueKey('library-row-${exercise.id}'),
    onTap: () => context.push('/library/${exercise.id}'),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exercise.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                splitMuscles(exercise.muscleGroups).join(' · '),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: context.look.mute),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        DifficultyBadge(level: exercise.tier),
      ],
    ),
  );
}
