import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/plan_levels.dart';
import '../../providers/plan_providers.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';
import 'lives_row.dart';
import 'start_plan_day.dart';

/// Home's way into plans: the next day of the active one, or the list.
class PlanHomeCard extends ConsumerWidget {
  const PlanHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(
      fontFamily: context.look.labelFont,
      color: context.look.mute,
    );
    final active = ref.watch(activePlanProvider).value;

    if (active == null) {
      return CyberPanel(
        onTap: () => context.push('/plans'),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Plans', style: text.titleLarge),
                  Text('Follow a ready-made plan', style: muted),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: context.look.mute),
          ],
        ),
      );
    }

    final plan = active.plan;
    final next = active.next;
    final step = next == null ? null : plan.steps[next];
    final name = active.level > 1
        ? '${plan.name} · Lv ${active.level}'
        : plan.name;
    final (title, detail) = switch (step) {
      null => (name, 'Plan complete'),
      _ => (
        '$name · Day ${next! + 1}',
        step.isRest ? 'Rest day' : stepLabel(step, active.level),
      ),
    };
    // Header, what is next, where, then one full-width button.
    return CyberPanel(
      onTap: () => context.push('/plans/${plan.key}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Up next',
                  style: text.labelMedium?.copyWith(color: context.look.mute),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/plans'),
                child: const Text('All plans'),
              ),
            ],
          ),
          Text(title, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(detail, style: muted),
          if (active.maxLives > 0) ...[
            const SizedBox(height: 8),
            LivesRow(active: active),
          ],
          if (step?.type != null) ...[
            const SizedBox(height: 12),
            const PlanPlacePicker(),
          ],
          if (step != null && !step.isRest) ...[
            const SizedBox(height: 12),
            StartPlanDayButton(active: active, label: 'Start'),
          ],
        ],
      ),
    );
  }
}
