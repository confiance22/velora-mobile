import 'package:flutter/material.dart';

/// The 72-frame turntable used by the login hero.
///
/// The bike idles through the bundled frames; a horizontal drag scrubs the
/// sequence and a short deceleration carries the last drag velocity. With
/// reduce-motion enabled there is no idle spin and no inertia, but dragging
/// still works. No sensors package is required.
class VeloraTurntableHero extends StatefulWidget {
  const VeloraTurntableHero({
    super.key,
    required this.reduced,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  final bool reduced;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  State<VeloraTurntableHero> createState() => _VeloraTurntableHeroState();
}

class _VeloraTurntableHeroState extends State<VeloraTurntableHero>
    with TickerProviderStateMixin {
  static const int frameCount = 72;
  static const double pixelsPerFrame = 6;

  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );
  late final AnimationController _fling = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  Tween<double>? _flingTween;
  double _dragFrames = 0;

  @override
  void initState() {
    super.initState();
    _fling.addStatusListener(_onFlingStatus);
    if (!widget.reduced) _idle.repeat();
  }

  @override
  void didUpdateWidget(covariant VeloraTurntableHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduced == oldWidget.reduced) return;
    if (widget.reduced) {
      _idle.stop();
      _fling.stop();
    } else if (!_idle.isAnimating) {
      _idle.repeat();
    }
  }

  @override
  void dispose() {
    _fling.removeStatusListener(_onFlingStatus);
    _idle.dispose();
    _fling.dispose();
    super.dispose();
  }

  void _onFlingStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || _flingTween == null) return;
    final end = _flingTween!.end ?? _dragFrames;
    if (mounted) {
      setState(() {
        _dragFrames = end;
        _flingTween = null;
      });
    }
    if (!widget.reduced && !_idle.isAnimating) _idle.repeat();
  }

  int get _frameIndex {
    final spin = widget.reduced ? 0.0 : _idle.value * frameCount;
    final fling = _flingTween?.evaluate(_fling) ?? 0;
    final total = spin + _dragFrames + fling;
    return (((total.round() % frameCount) + frameCount) % frameCount) + 1;
  }

  void _onDragStart(DragStartDetails details) {
    _fling.stop();
    _flingTween = null;
    if (!widget.reduced) _idle.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() => _dragFrames += details.delta.dx / pixelsPerFrame);
  }

  void _onDragEnd(DragEndDetails details) {
    if (widget.reduced) return;
    final velocity =
        (details.primaryVelocity ?? details.velocity.pixelsPerSecond.dx) /
        pixelsPerFrame;
    final clamped = velocity.clamp(-120.0, 120.0);
    if (clamped.abs() < 6) {
      _idle.repeat();
      return;
    }
    final start = _dragFrames;
    _flingTween = Tween<double>(begin: start, end: start + clamped * 0.35);
    _fling
      ..duration = Duration(
        milliseconds: (180 + clamped.abs() * 8).clamp(320, 1300).round(),
      )
      ..forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final animated = widget.reduced
        ? _fling
        : Listenable.merge(<Listenable>[_idle, _fling]);

    return AnimatedBuilder(
      animation: animated,
      builder: (context, _) {
        final index = _frameIndex.toString().padLeft(2, '0');
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          onHorizontalDragCancel: () {
            if (!widget.reduced) _idle.repeat();
          },
          child: Semantics(
            label: 'VELORA bike turntable. Drag horizontally to rotate.',
            child: Image.asset(
              'assets/images/bike_turntable/f_$index.webp',
              width: widget.width,
              height: widget.height,
              fit: widget.fit,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
            ),
          ),
        );
      },
    );
  }
}
