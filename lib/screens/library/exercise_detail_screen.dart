import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/coaching/coaching_library.dart';
import '../../data/database.dart';
import '../../domain/coaching.dart';
import '../../domain/library_filter.dart';
import '../../providers/library_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/cyber_panel.dart';
import '../../widgets/difficulty_badge.dart';

const _safetyCopy =
    "Written guidance can't see your form. If something hurts, stop and "
    'ask a qualified person.';

class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.exerciseId,
    this.coaching = kCoaching,
  });

  final int exerciseId;
  final Map<String, Coaching> coaching;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercises = ref.watch(libraryExercisesProvider);
    final all = exercises.value;
    final exercise = all?.where((e) => e.id == exerciseId).firstOrNull;

    if (all == null || exercise == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: exercises.isLoading
              ? const CircularProgressIndicator()
              : Text(
                  exercises.hasError
                      ? "Couldn't load exercises."
                      : 'Exercise not found.',
                ),
        ),
      );
    }

    final entry = coaching[exercise.name];
    final harder = all
        .where((e) => e.name == exercise.progressesTo)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Exercise')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ..._header(context, exercise),
                  if (entry == null)
                    _Section('How to', [Text(exercise.instructions)])
                  else
                    ..._coachingSections(entry),
                  if (harder != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        key: const ValueKey('harder-version'),
                        onPressed: () => context.push('/library/${harder.id}'),
                        child: Text('Harder version: ${harder.name}'),
                      ),
                    ),
                ],
              ),
            ),
            if (entry != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('start-practice'),
                    onPressed: () =>
                        context.push('/library/$exerciseId/practice'),
                    child: const Text('Practice'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _header(BuildContext context, ExercisesTableData exercise) {
    final text = Theme.of(context).textTheme;
    return [
      Text(exercise.name, style: text.headlineMedium),
      Text(
        splitMuscles(exercise.muscleGroups).join(' · '),
        style: text.bodyMedium?.copyWith(color: AppPalette.mute),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          DifficultyBadge(level: exercise.tier),
          Text(
            exercise.equipment == 'none'
                ? 'No equipment'
                : 'Needs: ${exercise.equipment}',
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(
        _safetyCopy,
        style: text.bodySmall?.copyWith(color: AppPalette.warn),
      ),
      const SizedBox(height: 12),
    ];
  }

  List<Widget> _coachingSections(Coaching c) => [
    if (c.repLine != null) _Section('What counts as a rep', [Text(c.repLine!)]),
    _Section('Setup', [for (final line in c.setup) Text('• $line')]),
    _Section('Movement steps', [
      for (var i = 0; i < c.steps.length; i++) Text('${i + 1}. ${c.steps[i]}'),
    ]),
    _Section('Breathing', [Text(c.breathing)]),
    _Section('Key cues', [for (final cue in c.cues) Text('• $cue')]),
    _Section('Common mistakes', [
      for (final m in c.mistakes) ...[
        Text(m.mistake),
        Text('Fix: ${m.fix}', style: const TextStyle(color: AppPalette.mute)),
      ],
    ]),
  ];
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.lines);

  final String title;
  final List<Widget> lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: CyberPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          for (final line in lines)
            Padding(padding: const EdgeInsets.only(top: 6), child: line),
        ],
      ),
    ),
  );
}
