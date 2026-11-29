import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/theme_extension.dart';

/// Solid, edge-defined surface. Replaces the old blurred glass treatment.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = EdgeInsets.zero,
    this.borderRadius = 20,
    this.onTap,
    this.accentColor,
    this.showBorder = true,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final VoidCallback? onTap;
  final Color? accentColor;
  final bool showBorder;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? velora.surfaceColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: showBorder
            ? Border.all(color: velora.borderColor, width: 1)
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (accentColor != null) Container(width: 3, color: accentColor),
            Expanded(
              child: Padding(padding: padding, child: child),
            ),
          ],
        ),
      ),
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: content,
        ),
      );
    }

    return Padding(padding: margin, child: content);
  }
}

/// Compatibility name for call sites that still import the old widget.
class GlassCard extends SurfaceCard {
  const GlassCard({
    super.key,
    required super.child,
    super.padding,
    super.margin,
    super.borderRadius,
    super.onTap,
    super.accentColor,
    super.showBorder,
    super.color,
  });
}
