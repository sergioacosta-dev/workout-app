import 'package:flutter/material.dart';

/// Progress strip of [total] segments. [current] is 0-based.
class SegmentBar extends StatelessWidget {
  const SegmentBar({super.key, required this.total, required this.current});

  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Container(
              key: Key(i < current
                  ? 'seg-done'
                  : i == current
                      ? 'seg-current'
                      : 'seg-todo'),
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                color: i < current
                    ? cs.primary
                    : i == current
                        ? cs.onSurface
                        : cs.surfaceContainerHighest,
              ),
            ),
          ),
      ],
    );
  }
}
