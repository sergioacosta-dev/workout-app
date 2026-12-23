import 'package:flutter/material.dart';

import '../../domain/plan_lives.dart';
import '../../providers/plan_providers.dart';
import '../../theme/app_look.dart';

/// Hearts for the lives left in a Standard run, a word for Hardcore, and
/// nothing for Casual.
class LivesRow extends StatelessWidget {
  const LivesRow({super.key, required this.active});

  final ActivePlan active;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontFamily: look.labelFont,
      color: look.mute,
    );
    if (active.maxLives == 0) {
      return active.mode == PlanMode.hardcore
          ? Text(
              'Hardcore · one missed day sends you back to Day 1',
              style: style,
            )
          : const SizedBox.shrink();
    }
    final note = active.setbacks > 0
        ? 'You missed a day with no lives left and went back.'
        : active.lives == 0
        ? 'No lives left. Missing a day sends you back to the week start.'
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Semantics(
              label: 'Lives: ${active.lives} of ${active.maxLives}',
              excludeSemantics: true,
              child: Row(
                children: [
                  for (var i = 0; i < active.maxLives; i++)
                    Icon(
                      i < active.lives ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: i < active.lives ? look.accent : look.line,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text('Lives', style: style),
          ],
        ),
        if (note != null) Text(note, style: style),
      ],
    );
  }
}
