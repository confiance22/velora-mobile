import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/motion.dart';

/// A 32-radius sheet with a glass header and a drag handle.
class VelSheet extends StatelessWidget {
  const VelSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 20),
    this.showHandle = true,
    this.maxHeightFactor = 0.92,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool showHandle;
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final reduced = VelMotion.reduced(context);
    final height = MediaQuery.sizeOf(context).height * maxHeightFactor;

    final surface = Container(
      constraints: BoxConstraints(maxHeight: height),
      decoration: BoxDecoration(
        color: velora.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(color: velora.borderColor),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: velora.isDark ? 0.6 : 0.18),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showHandle)
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: velora.textSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            Flexible(
              child: SingleChildScrollView(padding: padding, child: child),
            ),
          ],
        ),
      ),
    );

    if (reduced) return surface;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: surface,
      ),
    );
  }
}

Future<T?> showVelSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
  double maxHeightFactor = 0.92,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.ink.withValues(alpha: 0.48),
    enableDrag: dismissible,
    isDismissible: dismissible,
    builder: (sheetContext) => VelSheet(
      maxHeightFactor: maxHeightFactor,
      child: builder(sheetContext),
    ),
  );
}
