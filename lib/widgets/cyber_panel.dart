import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Panel with a 1px line border and a 3px colored rule on the left edge.
class CyberPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? rule;

  /// Makes the whole panel tappable; the ink paints on the panel's own
  /// Material, so it shows above the fill.
  final VoidCallback? onTap;
  const CyberPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.rule,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: AppPalette.card,
    shape: Border.all(color: AppPalette.line),
    child: InkWell(
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              key: const ValueKey('cyber-panel-rule'),
              width: 3,
              decoration: BoxDecoration(color: rule ?? AppPalette.accent),
            ),
            Expanded(child: Padding(padding: padding, child: child)),
          ],
        ),
      ),
    ),
  );
}
