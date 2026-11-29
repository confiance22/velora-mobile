import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/motion.dart';

class VButton extends StatelessWidget {
  const VButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.primary = true,
    this.expanded = true,
    this.color,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool primary;
  final bool expanded;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final background =
        color ?? (primary ? AppColors.lime : AppColors.surfaceRaised);
    final foreground = primary ? AppColors.midnight : AppColors.textPrimary;
    final reduced = MotionUtils.reduced(context);

    final child = SizedBox(
      height: height,
      width: expanded ? double.infinity : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: primary
              ? LinearGradient(
                  colors: <Color>[
                    background,
                    primary ? AppColors.aqua : background,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: primary ? null : background,
          boxShadow: <BoxShadow>[
            if (enabled && primary)
              BoxShadow(
                color: AppColors.lime.withValues(alpha: reduced ? 0.14 : 0.28),
                blurRadius: reduced ? 8 : 24,
                spreadRadius: -6,
              ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: enabled
                ? () {
                    unawaited(HapticFeedback.mediumImpact());
                    onPressed!();
                  }
                : null,
            child: Center(
              child: loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: foreground,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (icon != null) ...<Widget>[
                          Icon(icon, size: 19, color: foreground),
                          const SizedBox(width: 10),
                        ],
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: foreground),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );

    return Opacity(opacity: enabled ? 1 : 0.55, child: child);
  }
}
