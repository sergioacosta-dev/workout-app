import 'package:flutter/material.dart';

import '../theme/app_look.dart';

/// A panel drawn the way the current theme asks: an accent rule down the left
/// edge, a soft rounded card, or a single line across the top.
class CyberPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  /// Hazard: the colour of the left rule. Blush: the border colour. Minimal:
  /// the colour of the top line.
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
  Widget build(BuildContext context) {
    final look = context.look;
    final content = Padding(padding: padding, child: child);
    switch (look.panelStyle) {
      case PanelStyle.accentEdge:
        return Material(
          color: look.card,
          shape: Border.all(color: look.line),
          child: InkWell(
            onTap: onTap,
            // A Stack, not IntrinsicHeight: charts size themselves with
            // LayoutBuilder, which cannot report an intrinsic height.
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: content,
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 3,
                  child: Container(
                    key: const ValueKey('cyber-panel-rule'),
                    decoration: BoxDecoration(color: rule ?? look.accent),
                  ),
                ),
              ],
            ),
          ),
        );
      case PanelStyle.soft:
        final radius = BorderRadius.circular(look.panelRadius);
        return DecoratedBox(
          decoration: BoxDecoration(borderRadius: radius, boxShadow: look.shadows),
          child: Material(
            color: look.card,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: rule ?? look.line),
            ),
            child: InkWell(onTap: onTap, child: content),
          ),
        );
      case PanelStyle.ruled:
        return Material(
          color: Colors.transparent,
          shape: Border(top: BorderSide(color: rule ?? look.text)),
          child: InkWell(onTap: onTap, child: content),
        );
    }
  }
}
