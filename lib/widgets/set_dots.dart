import 'package:flutter/material.dart';

import '../theme/app_look.dart';

/// One dot per set. [current] is 1-based.
class SetDots extends StatelessWidget {
  const SetDots({super.key, required this.total, required this.current});

  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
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
                borderRadius: BorderRadius.circular(2),
                color: n < current ? look.accent : null,
                border: Border.all(
                  color: n <= current ? look.accent : look.line,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
