import 'package:flutter/material.dart';

import '../theme/app_look.dart';

/// Progress strip of [total] segments. [current] is 0-based.
class SegmentBar extends StatelessWidget {
  const SegmentBar({super.key, required this.total, required this.current});

  final int total;
  final int current;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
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
                color: i < current
                    ? look.accent
                    : i == current
                        ? look.text
                        : look.line,
              ),
            ),
          ),
      ],
    );
  }
}
