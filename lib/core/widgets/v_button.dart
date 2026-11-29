import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';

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
    this.height = 54,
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
    final velora = Theme.of(context).velora;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background =
        color ??
        (primary
            ? (isDark ? AppColors.accentOnDark : AppColors.black)
            : (isDark ? const Color(0xFF10181D) : AppColors.white));
    final foreground = color != null
        ? AppColors.white
        : (primary
              ? (isDark ? AppColors.black : AppColors.white)
              : (isDark ? AppColors.white : AppColors.black));

    final child = SizedBox(
      height: height,
      width: expanded ? double.infinity : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: enabled ? background : velora.borderColor,
          borderRadius: BorderRadius.circular(12),
          border: color == null && !primary
              ? Border.all(color: velora.borderColor)
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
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
                          Icon(icon, size: 18, color: foreground),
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

    return Opacity(opacity: enabled ? 1 : 0.5, child: child);
  }
}
