import 'package:flutter/material.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';

/// A sky-tinted skeleton block.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 20,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final base = velora.isDark ? AppColors.darkRaised : AppColors.sky100;
    final highlight = velora.isDark ? const Color(0xFF1D2A34) : AppColors.white;

    if (MediaQuery.disableAnimationsOf(context)) {
      return _box(base, widget.radius);
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final value = _controller.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(-1.6 + value * 3.2, -0.4),
              end: Alignment(-0.6 + value * 3.2, 0.4),
              colors: <Color>[base, highlight, base],
              stops: const <double>[0.25, 0.5, 0.75],
            ).createShader(bounds);
          },
          child: _box(base, widget.radius),
        );
      },
    );
  }

  Widget _box(Color colour, double radius) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: colour,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
