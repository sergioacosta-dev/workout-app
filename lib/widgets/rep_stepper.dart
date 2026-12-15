import 'package:flutter/material.dart';

import '../theme/app_look.dart';

/// Big-number stepper: minus / value / plus with a label underneath.
class RepStepper extends StatelessWidget {
  const RepStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.label = 'reps',
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              tooltip: 'Fewer',
              iconSize: 28,
              constraints: const BoxConstraints.tightFor(width: 56, height: 56),
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove),
            ),
            SizedBox(
              width: 96,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall
                    ?.copyWith(fontFamily: context.look.labelFont),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'More',
              iconSize: 28,
              constraints: const BoxConstraints.tightFor(width: 56, height: 56),
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        Text(
          label,
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
