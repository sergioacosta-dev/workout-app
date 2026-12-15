import 'package:flutter/material.dart';

import '../theme/app_look.dart';

class DifficultyBadge extends StatelessWidget {
  final String level;
  const DifficultyBadge({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (level.toLowerCase()) {
      'beginner' => scheme.tertiary,
      'intermediate' => scheme.primary,
      'advanced' => scheme.error,
      _ => scheme.onSurfaceVariant,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(level,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(
                color: color,
                fontFamily: context.look.labelFont,
              )),
    );
  }
}
