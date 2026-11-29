import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/theme_extension.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin = EdgeInsets.zero,
    this.borderRadius = 28,
    this.onTap,
    this.glowColor,
    this.showBorder = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final VoidCallback? onTap;
  final Color? glowColor;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final velora = theme.velora;
    final border = showBorder
        ? Border.all(color: glowColor ?? velora.glassBorder, width: 1)
        : null;

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: theme.velora.glassColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (glowColor ?? velora.glow).withValues(alpha: 0.35),
            blurRadius: 28,
            spreadRadius: -12,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Padding(padding: padding, child: child),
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
