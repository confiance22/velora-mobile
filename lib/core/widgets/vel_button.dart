import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/app_shadows.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';

enum VelButtonStyle { primary, secondary, ghost, danger }

/// VELORA's pill button.
///
/// Primary is always ink. Press scales to 0.97 with a haptic, the label morphs
/// into a loader or a check without changing size, and a changed [shakeToken]
/// shakes the button once for a UI-only credential error.
class VelButton extends StatefulWidget {
  const VelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = VelButtonStyle.primary,
    this.loading = false,
    this.success = false,
    this.expanded = true,
    this.height = 60,
    this.semanticLabel,
    this.background,
    this.shakeToken,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final VelButtonStyle style;
  final bool loading;
  final bool success;
  final bool expanded;
  final double height;
  final String? semanticLabel;
  final Color? background;
  final String? shakeToken;

  @override
  State<VelButton> createState() => _VelButtonState();
}

class _VelButtonState extends State<VelButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  bool get _enabled =>
      widget.onPressed != null && !widget.loading && !widget.success;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(covariant VelButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeToken == null ||
        widget.shakeToken == oldWidget.shakeToken ||
        VelMotion.reduced(context)) {
      return;
    }
    _shake.forward(from: 0);
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final dark = velora.isDark;

    final disabled = !_enabled && !widget.loading && !widget.success;

    final (background, foreground, border) = switch (widget.style) {
      VelButtonStyle.primary => (
        widget.background ?? AppColors.ink,
        AppColors.white,
        Colors.transparent,
      ),
      VelButtonStyle.secondary => (
        velora.glassColor,
        velora.textPrimary,
        velora.borderColor,
      ),
      VelButtonStyle.ghost => (
        Colors.transparent,
        velora.accentStrong,
        Colors.transparent,
      ),
      VelButtonStyle.danger => (
        AppColors.danger,
        AppColors.white,
        Colors.transparent,
      ),
    };

    final resolvedBackground =
        disabled && widget.style == VelButtonStyle.primary
        ? AppColors.ink.withValues(alpha: 0.35)
        : background;
    final resolvedForeground =
        disabled && widget.style == VelButtonStyle.primary
        ? foreground.withValues(alpha: 0.7)
        : foreground;
    final buttonOpacity = disabled && widget.style != VelButtonStyle.primary
        ? 0.45
        : 1.0;

    final content = AnimatedSwitcher(
      duration: VelMotion.duration(context, VelMotion.fast),
      switchInCurve: VelMotion.curve,
      switchOutCurve: VelMotion.curve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.9, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: widget.loading
          ? SizedBox(
              key: const ValueKey<String>('loading'),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation<Color>(resolvedForeground),
              ),
            )
          : widget.success
          ? Icon(
              PhosphorIconsFill.checkCircle,
              key: const ValueKey<String>('success'),
              color: resolvedForeground,
              size: 24,
            )
          : Row(
              key: const ValueKey<String>('label'),
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.icon != null) ...<Widget>[
                  Icon(widget.icon, size: 18, color: resolvedForeground),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: resolvedForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
    );

    final button = AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: VelMotion.duration(context, const Duration(milliseconds: 120)),
      curve: VelMotion.curve,
      child: AnimatedOpacity(
        opacity: buttonOpacity,
        duration: VelMotion.duration(context, VelMotion.fast),
        child: AnimatedContainer(
          duration: VelMotion.duration(context, VelMotion.fast),
          curve: VelMotion.curve,
          height: widget.height,
          width: widget.expanded ? double.infinity : null,
          padding: widget.expanded
              ? const EdgeInsets.symmetric(horizontal: 22)
              : const EdgeInsets.symmetric(horizontal: 26),
          decoration: BoxDecoration(
            color: resolvedBackground,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: border),
            boxShadow:
                widget.style == VelButtonStyle.primary && !dark && !disabled
                ? VelShadows.ink
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: _enabled
                  ? () {
                      unawaited(HapticFeedback.mediumImpact());
                      widget.onPressed!();
                    }
                  : null,
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );

    final shaken = AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        final decay = 1 - _shake.value;
        final offset = math.sin(_shake.value * math.pi * 8) * 10 * decay;
        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
      child: button,
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      child: shaken,
    );
  }
}

/// A compact icon-only circular button used on top of imagery.
class VelGlassIconButton extends StatelessWidget {
  const VelGlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 46,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final button = SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: velora.glassColor,
          shape: BoxShape.circle,
          border: Border.all(color: velora.borderColor),
          boxShadow: VelShadows.card,
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onPressed,
            icon: Icon(icon, size: 20, color: velora.textPrimary),
            tooltip: tooltip,
          ),
        ),
      ),
    );
    return button;
  }
}
