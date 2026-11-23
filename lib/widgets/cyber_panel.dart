import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Panel with a 1px line border and a 3px colored rule on the left edge.
class CyberPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? rule;
  const CyberPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.rule,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppPalette.card,
      border: Border.all(color: AppPalette.line),
    ),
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
  );
}
