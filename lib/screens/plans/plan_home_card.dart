import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/plan_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/cyber_panel.dart';
import 'start_plan_day.dart';

/// Home's way into plans: the next day of the active one, or the list.
class PlanHomeCard extends ConsumerWidget {
  const PlanHomeCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(
      fontFamily: AppTheme.mono,
      color: AppPalette.mute,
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
            const Icon(Icons.chevron_right, color: AppPalette.mute),
          ],
        ),
      );
    }

    final plan = active.plan;
    final next = active.next;
    final step = next == null ? null : plan.steps[next];
    final (title, detail) = switch (step) {
      null => (plan.name, 'Plan complete'),
      _ when step.isRest => ('${plan.name} · Day ${next! + 1}', 'Rest day'),
      _ => (
        '${plan.name} · Day ${next! + 1}',
        '${step.type!.label} · ${step.time}',
      ),
    };
    return CyberPanel(
      onTap: () => context.push('/plans/${plan.key}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Up next', style: text.labelMedium?.copyWith(
            color: AppPalette.mute,
          )),
          Text(title, style: text.titleLarge),
          Text(detail, style: muted),
          const SizedBox(height: 8),
          if (step != null && !step.isRest) const PlanPlacePicker(),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  onPressed: () => context.push('/plans'),
                  child: const Text('All plans'),
                ),
                if (step != null && !step.isRest)
                  StartPlanDayButton(active: active, label: 'Start'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
