import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/owned_equipment.dart';
import '../../domain/session_formula.dart';
import '../../domain/session_generator.dart';
import '../../domain/stat_engine.dart';
import '../../providers/database_provider.dart';
import '../../providers/plan_providers.dart';
import '../../providers/stats_provider.dart';

/// Opens the next workout of a plan: the saved one if the day was already
/// built, otherwise a new draft for the current place on the Review screen.
class StartPlanDayButton extends ConsumerStatefulWidget {
  const StartPlanDayButton({
    super.key,
    required this.active,
    required this.label,
  });

  /// Must have a [ActivePlan.next] that is a workout day.
  final ActivePlan active;
  final String label;

  @override
  ConsumerState<StartPlanDayButton> createState() => _StartPlanDayButtonState();
}

class _StartPlanDayButtonState extends ConsumerState<StartPlanDayButton> {
  var _busy = false;

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      await _open();
    } catch (e, st) {
      debugPrint('Could not start plan day: $e\n$st');
      if (mounted) _say('Could not start that workout. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open() async {
    final (:run, :plan, done: _, :next) = widget.active;
    final index = next!;
    final db = ref.read(databaseProvider);
    final saved = await db.planDao.routineForStep(run.id, index);
    if (!mounted) return;
    if (saved != null) {
      context.push('/workout/${saved.id}');
      return;
    }

    final step = plan.steps[index];
    final profile = await db.userProfileDao.getProfile();
    final place = await db.placeDao.placeFor(null);
    final pool = await db.exerciseDao.getAllExercises();
    if (!mounted) return;
    final level = levelFromProfile(profile?.level ?? '');
    final equipment = OwnedEquipment.decode(
      place?.equipment ?? '',
    ).eligibilityCounts;
    final formula = defaultFormula(
      goal: profile?.goal ?? '',
      time: step.time!,
      type: step.type!,
    );
    final stats = ref.read(statsProvider).value;
    final fill = fillFormula(
      pool: pool,
      formula: formula,
      availableEquipment: equipment,
      level: level,
      type: step.type!,
      weakness: stats != null && stats.hasHistory
          ? weaknessOf(stats.stats)
          : null,
    );
    if (fill.exercises.isEmpty) {
      _say('No exercises match your equipment.');
      return;
    }
    context.push(
      '/generate/review',
      extra: GenerateDraft(
        exercises: fill.exercises,
        formula: formula,
        level: level,
        availableEquipment: equipment,
        placeId: place?.id,
        type: step.type!,
        planDay: (
          runId: run.id,
          step: index,
          name: '${plan.name} · Day ${index + 1}',
        ),
      ),
    );
  }

  void _say(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(minimumSize: const Size(96, 48)),
    onPressed: _busy ? null : _start,
    child: Text(widget.label),
  );
}
