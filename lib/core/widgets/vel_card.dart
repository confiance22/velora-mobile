import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/app_shadows.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';

/// The card material: white (or dark surface), 28 radius, hairline and a
/// layered blue-tinted shadow. Set [ink] for the black hero material.
class VelCard extends StatelessWidget {
  const VelCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin = EdgeInsets.zero,
    this.radius = 28,
    this.onTap,
    this.color,
    this.gradient,
    this.ink = false,
    this.border = true,
    this.shadow = true,
    this.clip = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final bool ink;
  final bool border;
  final bool shadow;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final background = color ?? (ink ? AppColors.ink : velora.surfaceColor);
    final line = ink
        ? AppColors.white.withValues(alpha: 0.1)
        : velora.borderColor;

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? background : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: line, width: 1) : null,
        boxShadow: shadow ? (ink ? VelShadows.ink : VelShadows.card) : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: clip
            ? Padding(padding: padding, child: child)
            : SizedBox(width: double.infinity, child: child),
      ),
    );

    if (onTap != null) {
      content = Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap!();
          },
          borderRadius: BorderRadius.circular(radius),
          child: content,
        ),
      );
    }

    return Padding(padding: margin, child: content);
  }
}

/// Compatibility alias. Existing call sites can keep using [SurfaceCard].
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.margin = EdgeInsets.zero,
    this.borderRadius = 28,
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
    return VelCard(
      padding: padding,
      margin: margin,
      radius: borderRadius,
      onTap: onTap,
      color: color,
      border: showBorder,
      child: accentColor == null
          ? child
          : Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  width: 3,
                  margin: const EdgeInsets.only(right: 14),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Expanded(child: child),
              ],
            ),
    );
  }
}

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

/// A tiny press-scale wrapper used on custom tappable cards.
class VelPressable extends StatefulWidget {
  const VelPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.radius = 28,
    this.scale = 0.975,
  });

  final Widget child;
  final VoidCallback onTap;
  final double radius;
  final double scale;

  @override
  State<VelPressable> createState() => _VelPressableState();
}

class _VelPressableState extends State<VelPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1,
        duration: VelMotion.duration(
          context,
          const Duration(milliseconds: 140),
        ),
        curve: VelMotion.curve,
        child: widget.child,
      ),
    );
  }
}
