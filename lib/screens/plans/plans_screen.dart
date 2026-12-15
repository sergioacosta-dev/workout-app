import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/plans.dart';
import '../../providers/plan_providers.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';

class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final activeKey = ref.watch(activePlanProvider).value?.plan.key;
    return Scaffold(
      appBar: AppBar(title: const Text('Plans')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final plan in kPlans)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CyberPanel(
                  onTap: () => context.push('/plans/${plan.key}'),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(plan.name, style: text.titleLarge),
                      const SizedBox(height: 4),
                      Text(plan.blurb),
                      const SizedBox(height: 4),
                      Text(
                        '${plan.steps.length} days'
                        '${plan.key == activeKey ? ' · In progress' : ''}',
                        style: text.bodySmall?.copyWith(
                          fontFamily: context.look.labelFont,
                          color: plan.key == activeKey
                              ? context.look.accent
                              : context.look.mute,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
