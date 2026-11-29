import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';

/// Flat VELORA canvas.
///
/// No blobs, no gradients, no blur. The small corner marks are deliberate
/// wayfinding details that give the screen a fixed orientation.
class AppCanvas extends StatelessWidget {
  const AppCanvas({super.key, required this.child, this.showMarks = true});

  final Widget child;
  final bool showMarks;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final markColor = Theme.of(context).brightness == Brightness.dark
        ? AppColors.greenMint
        : AppColors.black;

    return DecoratedBox(
      decoration: BoxDecoration(color: velora.canvasColor),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (showMarks) ...<Widget>[
            Positioned(
              top: 0,
              left: 0,
              child: Container(width: 4, height: 44, color: AppColors.green),
            ),
            Positioned(
              top: 18,
              right: 18,
              child: Container(width: 10, height: 10, color: markColor),
            ),
          ],
          child,
        ],
      ),
    );
  }
}

/// Kept as a compatibility name while call sites migrate to [AppCanvas].
class GradientBackground extends AppCanvas {
  const GradientBackground({super.key, required super.child});
}
