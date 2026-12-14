import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/equipment_catalog.dart';
import '../../domain/equipment_needs.dart';
import '../../domain/plan_levels.dart';
import '../../domain/rep_range.dart';
import '../../domain/session_formula.dart';
import '../../domain/session_generator.dart';
import '../../domain/stat_engine.dart';
import '../../providers/database_provider.dart';
import '../../providers/routine_providers.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/cyber_panel.dart';

// ponytail: rough seconds-per-set assumption for rep-based exercises (no
// durationSec recorded) when estimating total routine length. ~10 reps at a
// few seconds each. Upgrade to a per-exercise tempo if estimates need to be
// more accurate than "rough".
const _repSetSeconds = 30;

/// Review screen between Generate and Start: remove/swap/regenerate
/// exercises, then save the draft as a routine (for later, or start now).
class ReviewWorkoutScreen extends ConsumerStatefulWidget {
  const ReviewWorkoutScreen({super.key, required this.draft});

  final GenerateDraft draft;

  @override
  ConsumerState<ReviewWorkoutScreen> createState() =>
      _ReviewWorkoutScreenState();
}

class _ReviewWorkoutScreenState extends ConsumerState<ReviewWorkoutScreen> {
  // List.of(...): the draft's list may be fixed-length, so aliasing it
  // directly would make removeAt() throw. Copy into a growable list here
  // and in _regenerate().
  late List<GeneratedExercise> _exercises = List.of(widget.draft.exercises);

  Future<void> _swap(int index) async {
    // Capture the target before awaiting: a Remove/Regenerate meanwhile can
    // shift or replace the list, so the index alone is no longer trustworthy.
    final target = _exercises[index];
    final pool = await ref.read(databaseProvider).exerciseDao.getAllExercises();
    final replacement = pickReplacement(
      pool: pool,
      excludeExerciseIds: _exercises.map((g) => g.exercise.id).toSet(),
      availableEquipment: widget.draft.availableEquipment,
      role: target.role,
      level: widget.draft.level,
      type: widget.draft.type,
      targets: widget.draft.targets,
      machineSeconds:
          isCardioMachine(target.exercise) ? target.durationSec : null,
    );
    if (!mounted) return;
    if (replacement == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No other exercise fits this equipment and slot.'),
        ),
      );
      return;
    }
    final current = _exercises.indexWhere(
      (g) => g.exercise.id == target.exercise.id,
    );
    if (current == -1) return;
    // A swapped machine keeps the old length, which is already levelled.
    setState(
      () => _exercises[current] = isCardioMachine(target.exercise)
          ? replacement
          : _levelled(replacement),
    );
  }

  /// Plan days get harder with the plan's level; other workouts are level 1.
  GeneratedExercise _levelled(GeneratedExercise g) =>
      exerciseAtLevel(g, widget.draft.planDay?.level ?? 1);

  void _remove(int index) {
    setState(() => _exercises.removeAt(index));
  }

  Future<void> _regenerate() async {
    final pool = await ref.read(databaseProvider).exerciseDao.getAllExercises();
    final snapshot = ref.read(statsProvider).value;
    final fill = fillFormula(
      pool: pool,
      formula: widget.draft.formula,
      availableEquipment: widget.draft.availableEquipment,
      level: widget.draft.level,
      type: widget.draft.type,
      targets: widget.draft.targets,
      weakness: snapshot != null && snapshot.hasHistory
          ? weaknessOf(snapshot.stats)
          : null,
    );
    if (!mounted) return;
    setState(() => _exercises = fill.exercises.map(_levelled).toList());
  }

  int _estimatedMinutes() {
    final totalSeconds = _exercises.fold<int>(0, (sum, g) {
      final perSet = g.durationSec ?? _repSetSeconds;
      return sum + g.sets * perSet;
    });
    return (totalSeconds / 60).round();
  }

  Future<String?> _promptForName() async {
    final today = DateTime.now().toIso8601String().split('T').first;
    final type = widget.draft.type;
    final targets = widget.draft.targets;
    final kind = targets.isNotEmpty
        ? targets.map((t) => t.label).join(' + ')
        : type == WorkoutType.forYou
        ? 'Mixed'
        : type.label;
    final controller = TextEditingController(text: '$kind · $today');
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Save routine'),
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
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _save({required bool startNow}) async {
    // A plan day already has its name.
    final planDay = widget.draft.planDay;
    final name = planDay?.name ?? await _promptForName();
    if (name == null || name.isEmpty) return;
    if (!mounted) return;

    final db = ref.read(databaseProvider);
    final routineId = await db.routineDao.createRoutine(
      name: name,
      description: '',
      style: 'mixed',
      goal: '',
      level: widget.draft.level.name,
      equipment: equipmentSummary(
        _exercises.map((g) => g.exercise.equipment),
      ),
      estimatedMinutes: _estimatedMinutes(),
      source: planDay == null ? 'custom' : 'plan',
      placeId: widget.draft.placeId,
      planRunId: planDay?.runId,
      planStep: planDay?.step,
    );
    for (var i = 0; i < _exercises.length; i++) {
      final g = _exercises[i];
      await db.routineDao.addExerciseToRoutine(
        routineId: routineId,
        exerciseId: g.exercise.id,
        sortOrder: i,
        sets: g.sets,
        reps: g.reps,
        durationSec: g.durationSec,
        restSec: g.restSec,
      );
    }
    ref.invalidate(myRoutinesProvider);
    if (!mounted) return;
    if (startNow) {
      context.go('/workout/$routineId');
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _exercises.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Workout'),
        actions: [
          if (!widget.draft.fixed)
            TextButton(
              onPressed: _regenerate,
              child: const Text('Regenerate'),
            ),
        ],
      ),
      body: _exercises.isEmpty
          ? Center(
              child: Text(
                widget.draft.fixed
                    ? 'No exercises left. Go back and start the day again.'
                    : 'No exercises left — regenerate to try again.',
              ),
            )
          : ListView.builder(
              itemCount: _exercises.length,
              itemBuilder: (context, index) {
                final g = _exercises[index];
                final scheme = Theme.of(context).colorScheme;
                final text = Theme.of(context).textTheme;
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: CyberPanel(
                    onTap: () => context.push('/library/${g.exercise.id}'),
                    padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.exercise.name, style: text.titleMedium),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: scheme.secondary.withValues(
                                          alpha: 0.6,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      g.role.name,
                                      style: text.labelSmall?.copyWith(
                                        color: scheme.secondary,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    prescriptionText(
                                        g.sets, g.reps, g.durationSec),
                                    style: text.bodySmall?.copyWith(
                                      fontFamily: AppTheme.mono,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (!widget.draft.fixed)
                          IconButton(
                            icon: const Icon(Icons.swap_horiz),
                            tooltip: 'Swap exercise',
                            onPressed: () => _swap(index),
                          ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          tooltip: 'Remove exercise',
                          onPressed: () => _remove(index),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: canSave ? () => _save(startNow: false) : null,
                  child: const Text('Save for later'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: canSave ? () => _save(startNow: true) : null,
                  child: const Text('Save & Start'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
