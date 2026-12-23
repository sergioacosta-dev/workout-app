import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/plan_levels.dart';
import '../../domain/plan_lives.dart';
import '../../domain/plans.dart';
import '../../providers/database_provider.dart';
import '../../providers/plan_providers.dart';
import '../../theme/app_look.dart';
import 'lives_row.dart';
import 'start_plan_day.dart';

/// A plan's days, with the button to start it or its next workout.
class PlanDetailScreen extends ConsumerStatefulWidget {
  const PlanDetailScreen({super.key, required this.planKey});

  final String planKey;

  @override
  ConsumerState<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends ConsumerState<PlanDetailScreen> {
  String get planKey => widget.planKey;

  /// What the next new run will use.
  PlanMode _mode = PlanMode.casual;

  @override
  Widget build(BuildContext context) {
    final plan = planByKey(planKey);
    if (plan == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Plan not found.')),
      );
    }
    final state = ref.watch(activePlanProvider);
    final active = state.value;
    final mine = active?.plan.key == planKey ? active : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          (mine?.level ?? 1) > 1
              ? '${plan.name} · Lv ${mine!.level}'
              : plan.name,
        ),
        actions: [
          if (mine != null)
            PopupMenuButton<String>(
              tooltip: 'Plan options',
              onSelected: (choice) => choice == 'restart'
                  ? _restart(context, ref, mine.mode)
                  : _quit(context, ref, mine.run.id),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'restart', child: Text('Restart plan')),
                PopupMenuItem(value: 'quit', child: Text('Quit plan')),
              ],
            ),
        ],
      ),
      body: ListView.builder(
        itemCount: plan.steps.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(plan.blurb),
                  if (mine != null) ...[
                    const SizedBox(height: 12),
                    LivesRow(active: mine),
                  ],
                ],
              ),
            );
          }
          final index = i - 1;
          final step = plan.steps[index];
          final done = mine?.done.contains(index) ?? false;
          final next = mine?.next == index;
          return ListTile(
            leading: Icon(
              done
                  ? Icons.check_circle
                  : next
                  ? Icons.play_circle
                  : Icons.circle_outlined,
              color: done || next ? context.look.accent : context.look.line,
              semanticLabel: done
                  ? 'Done'
                  : next
                  ? 'Next'
                  : 'Not done',
            ),
            title: Text('Day ${index + 1}'),
            subtitle: Text(stepLabel(step, mine?.level ?? 1)),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: state.isLoading && !state.hasValue
              ? const SizedBox(height: 48)
              : _action(context, ref, plan, mine, active),
        ),
      ),
    );
  }

  Widget _action(
    BuildContext context,
    WidgetRef ref,
    WorkoutPlan plan,
    ActivePlan? mine,
    ActivePlan? active,
  ) {
    if (mine == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<PlanMode>(
            segments: [
              for (final m in PlanMode.values)
                ButtonSegment(value: m, label: Text(m.label)),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          const SizedBox(height: 8),
          Text(_modeBlurb(plan, _mode)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => _begin(context, ref, replacing: active?.plan.name),
            child: const Text('Start plan'),
          ),
        ],
      );
    }
    final next = mine.next;
    if (next == null) {
      return _complete(context, ref, mine);
    }
    if (plan.steps[next].isRest) {
      return const Text('Rest day. Your next workout will be ready soon.');
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (plan.steps[next].type != null) ...[
          const PlanPlacePicker(),
          const SizedBox(height: 8),
        ],
        StartPlanDayButton(active: mine, label: 'Start Day ${next + 1}'),
      ],
    );
  }

  String _modeBlurb(WorkoutPlan plan, PlanMode mode) => switch (mode) {
    PlanMode.casual => 'No lives. Missed days just wait.',
    PlanMode.standard =>
      '${maxLivesFor(plan, mode)} lives. Each missed day costs one, and '
          '7 days on time earns one back. With none left, a missed day '
          'sends you back to the start of the week.',
    PlanMode.hardcore => 'No lives. One missed day sends you back to Day 1.',
  };

  /// The way into the next, harder run.
  Widget _complete(BuildContext context, WidgetRef ref, ActivePlan mine) {
    final top = mine.level >= kMaxPlanLevel;
    final (message, button) = !mine.counted
        ? (
            'Plan finished, but under 80% of the sets were logged, so the '
                'level stays.',
            'Replay Lv ${mine.level}',
          )
        : top
        ? ('Plan complete at the top level.', 'Replay Lv ${mine.level}')
        : ('Plan complete. Nice work.', 'Start Lv ${mine.level + 1}');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(message),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () => _write(
            context,
            ref,
            () => ref
                .read(databaseProvider)
                .planDao
                .startRun(planKey, mode: mine.mode),
          ),
          child: Text(button),
        ),
      ],
    );
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String yes,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(title),
          content: const Text('Your logged workouts are kept.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(yes),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _begin(
    BuildContext context,
    WidgetRef ref, {
    String? replacing,
  }) async {
    if (replacing != null &&
        !await _confirm(
          context,
          title: 'Replace $replacing?',
          yes: 'Replace',
        )) {
      return;
    }
    if (!context.mounted) return;
    await _write(
      context,
      ref,
      () => ref.read(databaseProvider).planDao.startRun(planKey, mode: _mode),
    );
  }

  Future<void> _restart(
    BuildContext context,
    WidgetRef ref,
    PlanMode mode,
  ) async {
    if (!await _confirm(
      context,
      title: 'Restart from Day 1?',
      yes: 'Restart',
    )) {
      return;
    }
    if (!context.mounted) return;
    await _write(
      context,
      ref,
      () => ref.read(databaseProvider).planDao.startRun(planKey, mode: mode),
    );
  }

  Future<void> _quit(BuildContext context, WidgetRef ref, int runId) async {
    if (!await _confirm(context, title: 'Quit this plan?', yes: 'Quit')) return;
    if (!context.mounted) return;
    await _write(
      context,
      ref,
      () => ref.read(databaseProvider).planDao.endRun(runId),
    );
  }

  Future<void> _write(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() change,
  ) async {
    try {
      await change();
      ref.invalidate(activePlanProvider);
    } catch (e, st) {
      debugPrint('Could not change plan: $e\n$st');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save. Please try again.')),
        );
      }
    }
  }
}
