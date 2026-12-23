import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/daos/place_dao.dart';
import '../../domain/equipment_eligibility.dart';
import '../../domain/owned_equipment.dart';
import '../../domain/plan_levels.dart';
import '../../domain/session_formula.dart';
import '../../domain/session_generator.dart';
import '../../domain/stat_engine.dart';
import '../../providers/database_provider.dart';
import '../../providers/place_providers.dart';
import '../../providers/plan_providers.dart';
import '../../providers/stats_provider.dart';
import '../../theme/app_look.dart';

/// Where today's plan workout happens. Picking one makes it the current place,
/// the same as on Generate.
class PlanPlacePicker extends ConsumerWidget {
  const PlanPlacePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(placesProvider).value ?? const [];
    final current = currentOf(places)?.id;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final place in places)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(place.name),
                selected: place.id == current,
                selectedColor: context.look.accent.withValues(alpha: 0.2),
                side: BorderSide(
                  color: place.id == current
                      ? context.look.accent
                      : context.look.line,
                ),
                shape: const RoundedRectangleBorder(),
                onSelected: (_) => _use(context, ref, place.id),
              ),
            ),
          TextButton(
            onPressed: () => context.push('/places'),
            child: const Text('Manage places'),
          ),
        ],
      ),
    );
  }

  Future<void> _use(BuildContext context, WidgetRef ref, int id) async {
    try {
      await ref.read(databaseProvider).placeDao.markUsed(id);
    } catch (e, st) {
      debugPrint('Could not switch place: $e\n$st');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not switch place.')),
        );
      }
    }
  }
}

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
    final active = widget.active;
    final (run, plan, next, level) = (
      active.run,
      active.plan,
      active.next,
      active.level,
    );
    final index = next!;
    final db = ref.read(databaseProvider);
    final place = await db.placeDao.placeFor(null);
    final equipment = OwnedEquipment.decode(
      place?.equipment ?? '',
    ).eligibilityCounts;
    final pool = await db.exerciseDao.getAllExercises();
    final saved = await db.planDao.routineForStep(
      run.id,
      index,
      placeId: place?.id,
      // Rituals need no equipment, so the saved day fits any place.
      anyPlace: plan.steps[index].moves != null,
    );
    if (saved != null) {
      // Rebuild if the equipment has changed since it was saved.
      final ids = {
        for (final r in await db.routineDao.getRoutineExercises(saved.id))
          r.exerciseId,
      };
      final stillPossible = pool
          .where((e) => ids.contains(e.id))
          .every((e) => canDo(e, equipment));
      if (!mounted) return;
      if (stillPossible) {
        context.push('/workout/${saved.id}');
        return;
      }
    }

    final step = plan.steps[index];
    final profile = await db.userProfileDao.getProfile();
    if (!mounted) return;
    final fitness = levelFromProfile(profile?.level ?? '');
    final planDay = (
      runId: run.id,
      step: index,
      name: '${plan.name}${level > 1 ? ' · Lv $level' : ''} · Day ${index + 1}',
      level: level,
    );
    if (step.moves case final moves?) {
      final byName = {for (final e in pool) e.name: e};
      context.push(
        '/generate/review',
        extra: GenerateDraft(
          exercises: [
            for (final m in movesAtLevel(moves, level))
              GeneratedExercise(
                // Seeded on every launch; a gap throws and _start reports it.
                exercise: byName[m.name]!,
                role: m.role,
                sets: m.sets,
                reps: m.reps,
                durationSec: m.seconds,
                restSec: m.restSec,
              ),
          ],
          formula: const SessionFormula([]),
          level: fitness,
          availableEquipment: equipment,
          placeId: place?.id,
          planDay: planDay,
          fixed: true,
        ),
      );
      return;
    }
    final formula = defaultFormula(
      goal: profile?.goal ?? '',
      time: timeAtLevel(step.time!, level),
      type: step.type!,
    );
    final stats = ref.read(statsProvider).value;
    final fill = fillFormula(
      pool: pool,
      formula: formula,
      availableEquipment: equipment,
      level: fitness,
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
        exercises: [for (final g in fill.exercises) exerciseAtLevel(g, level)],
        formula: formula,
        level: fitness,
        availableEquipment: equipment,
        placeId: place?.id,
        type: step.type!,
        planDay: planDay,
      ),
    );
  }

  void _say(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => FilledButton(
    style: FilledButton.styleFrom(minimumSize: const Size(96, 48)),
    onPressed: _busy ? null : _start,
    child: Text(widget.label),
  );
}
