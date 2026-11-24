import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/assessment_ladder.dart';
import '../providers/assessment_providers.dart';
import '../theme/app_theme.dart';
import 'cyber_panel.dart';

/// Home card that starts or continues the starting-level assessment; hidden
/// once a level has settled (and while loading or on error).
class StartingLevelCard extends ConsumerWidget {
  const StartingLevelCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(assessmentStateProvider).value;
    if (state == null || state is Settled) return const SizedBox.shrink();

    final (title, subtitle, level) = switch (state) {
      NotStarted() => (
        'Find your starting level',
        'A short bodyweight workout. Rate how it felt and your stats start in the right place.',
        1,
      ),
      Offer(:final level, :final easier) => (
        easier ? 'Try an easier level' : 'Try level $level',
        'Level $level of $kAssessmentLevels · about 10 minutes',
        level,
      ),
      Settled() => ('', '', 1),
    };
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CyberPanel(
        onTap: () => startAssessment(ref, context, level),
        rule: AppPalette.accent,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.insights, color: AppPalette.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: AppTheme.mono,
                      color: AppPalette.mute,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppPalette.mute),
          ],
        ),
      ),
    );
  }
}
