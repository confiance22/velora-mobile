import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:velora_app/core/theme/theme_extension.dart';

class ShimmerBox extends StatelessWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 12,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: velora.surfaceColor,
      highlightColor: velora.canvasColor,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: dark ? velora.canvasColor : velora.surfaceColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: velora.borderColor),
        ),
      ),
    );
  }
}
