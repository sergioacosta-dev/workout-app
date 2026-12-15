import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/coaching/coaching_library.dart';
import '../../data/database.dart';
import '../../domain/coaching.dart';
import '../../domain/owned_equipment.dart';
import '../../domain/practice_plan.dart';
import '../../providers/library_providers.dart';
import '../../providers/place_providers.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';
import 'practice_run_view.dart';
import 'self_check_view.dart';

const _safetyCopy = 'Move slowly. Stop if anything hurts.';

enum _Stage { setup, run, check }

/// One exercise: set up, practice, self-check. Writes nothing to the database.
class PracticeScreen extends ConsumerStatefulWidget {
  const PracticeScreen({
    super.key,
    required this.exerciseId,
    this.coaching = kCoaching,
  });

  final int exerciseId;
  final Map<String, Coaching> coaching;

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  _Stage _stage = _Stage.setup;
  int _timerSeconds = kTimerDefault;

  void _go(_Stage stage) => setState(() => _stage = stage);

  @override
  Widget build(BuildContext context) {
    final exercises = ref.watch(libraryExercisesProvider);
    final exercise = exercises.value
        ?.where((e) => e.id == widget.exerciseId)
        .firstOrNull;
    final entry = exercise == null ? null : widget.coaching[exercise.name];

    return Scaffold(
      appBar: AppBar(title: Text(exercise?.name ?? 'Practice')),
      body: SafeArea(
        child: exercise == null || entry == null
            ? Center(
                child: exercises.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('No practice for this exercise.'),
              )
            : Column(
                children: [
                  Expanded(child: _stageView(exercise, entry)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Text(
                      _safetyCopy,
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: context.look.warn),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _stageView(ExercisesTableData exercise, Coaching entry) {
    final mode = practiceMode(
      role: exercise.role,
      isHold: exercise.isHold,
      timerOnly: entry.timerOnly,
    );
    return switch (_stage) {
      _Stage.setup => _setup(exercise, entry, mode),
      _Stage.run => PracticeRunView(
        sides: practiceScript(
          mode: mode,
          oneSided: entry.oneSided,
          startsWithLift: entry.startsWithLift,
          timerSeconds: _timerSeconds,
        ),
        cues: entry.cues,
        timedWord: exercise.isHold ? 'HOLD' : 'GO',
        onFinished: () => _go(_Stage.check),
      ),
      _Stage.check => SelfCheckView(
        mistakes: entry.mistakes,
        onAgain: () => _go(_Stage.setup),
        onDone: () => context.pop(),
      ),
    };
  }

  Widget _setup(
    ExercisesTableData exercise,
    Coaching entry,
    PracticeMode mode,
  ) {
    final place = ref.watch(currentPlaceProvider).value;
    final advice = weightAdvice(
      equipment: exercise.equipment,
      requiredQty: exercise.requiredQty,
      owned: OwnedEquipment.decode(place?.equipment ?? ''),
    );
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CyberPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Set up', style: text.titleMedium),
                    for (final line in entry.setup)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('• $line'),
                      ),
                  ],
                ),
              ),
              if (advice != null) ...[
                const SizedBox(height: 12),
                Text(advice, style: text.titleMedium),
                if (place != null)
                  Text('Showing: ${place.name}', style: text.bodySmall),
              ],
              const SizedBox(height: 12),
              if (mode == PracticeMode.paced)
                Text(
                  entry.startsWithLift
                      ? '$kPracticeReps slow reps: lift 1 second, hold 1, lower 3.'
                      : '$kPracticeReps slow reps: lower 3 seconds, hold 1, lift 1.',
                )
              else
                _timerPicker(),
              if (entry.oneSided) const Text('One side at a time.'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _go(_Stage.run),
              child: const Text('Start'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _timerPicker() {
    void change(int delta) => setState(
      () => _timerSeconds = (_timerSeconds + delta).clamp(kTimerMin, kTimerMax),
    );
    return Row(
      children: [
        const Expanded(child: Text('Timer')),
        IconButton(
          key: const ValueKey('timer-minus'),
          tooltip: 'Less time',
          icon: const Icon(Icons.remove),
          onPressed: _timerSeconds > kTimerMin
              ? () => change(-kTimerStep)
              : null,
        ),
        Text('$_timerSeconds s'),
        IconButton(
          key: const ValueKey('timer-plus'),
          tooltip: 'More time',
          icon: const Icon(Icons.add),
          onPressed: _timerSeconds < kTimerMax
              ? () => change(kTimerStep)
              : null,
        ),
      ],
    );
  }
}
