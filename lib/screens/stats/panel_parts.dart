import 'package:flutter/material.dart';

import '../../domain/stat_history.dart';
import '../../theme/app_look.dart';
import '../../widgets/cyber_panel.dart';

/// The weekly point 4 weeks before the last one.
const int kFourWeeksAgo = kHistoryWeeks - 5;

/// "this week" for the last of the weekly values, else "3w ago".
String weeksAgo(int i) =>
    i == kHistoryWeeks - 1 ? 'this week' : '${kHistoryWeeks - 1 - i}w ago';

/// A titled panel, with an optional value on the right and a line below.
class StatPanel extends StatelessWidget {
  const StatPanel({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.note,
  });

  final String title;
  final Widget child;
  final String? trailing;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    final mute = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontFamily: look.labelFont,
      color: look.mute,
      letterSpacing: 1.2,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CyberPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                Text(look.label(title), style: mute),
                if (trailing != null)
                  Text(trailing!, style: mute?.copyWith(color: look.accent)),
              ],
            ),
            const SizedBox(height: 8),
            child,
            if (note != null) ...[
              const SizedBox(height: 8),
              Text(note!, style: mute),
            ],
          ],
        ),
      ),
    );
  }
}
