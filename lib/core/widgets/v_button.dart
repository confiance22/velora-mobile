import 'package:flutter/material.dart';

import 'package:velora_app/core/widgets/vel_button.dart';

/// Source-compatible wrapper around [VelButton] for older call sites.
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
    return VelButton(
      label: label,
      onPressed: onPressed,
      icon: icon,
      loading: loading,
      expanded: expanded,
      height: height,
      background: color,
      style: primary || color != null
          ? VelButtonStyle.primary
          : VelButtonStyle.secondary,
    );
  }
}
