import 'package:flutter/material.dart';

/// One dot per set. [current] is 1-based.
class SetDots extends StatelessWidget {
  const SetDots({super.key, required this.total, required this.current});

  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var n = 1; n <= total; n++)
          Semantics(
            label: 'Set $n of $total',
            child: Container(
              key: Key(n < current
                  ? 'dot-done'
                  : n == current
                      ? 'dot-current'
                      : 'dot-todo'),
              width: 14,
              height: 14,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: n < current
                    ? cs.tertiary
                    : n == current
                        ? null
                        : cs.surfaceContainerHighest,
                border: n == current
                    ? Border.all(color: cs.primary, width: 2)
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
