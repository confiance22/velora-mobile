import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/utils/color_utils.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/utils/price_utils.dart';
import 'package:velora_app/core/widgets/error_state.dart';
import 'package:velora_app/core/widgets/glass_card.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';
import 'package:velora_app/features/fleet/presentation/providers/fleet_providers.dart';

class BikeDetailScreen extends ConsumerStatefulWidget {
  const BikeDetailScreen({super.key, required this.bikeId});

  final int bikeId;

  @override
  ConsumerState<BikeDetailScreen> createState() => _BikeDetailScreenState();
}

class _BikeDetailScreenState extends ConsumerState<BikeDetailScreen> {
  String? _selectedColor;
  WebViewController? _controller;
  bool _modelReady = false;
  Timer? _loaderTimeout;

  static const String _colorBridgeJs = r'''
(function () {
  function cleanHex(hex) {
    var value = String(hex || '#C6FF00').replace('#', '');
    if (value.length === 8) value = value.substring(0, 6);
    if (value.length !== 6) value = 'C6FF00';
    return value;
  }

  function factor(hex) {
    var value = cleanHex(hex);
    return [
      parseInt(value.substring(0, 2), 16) / 255,
      parseInt(value.substring(2, 4), 16) / 255,
      parseInt(value.substring(4, 6), 16) / 255,
      1
    ];
  }

  function viewer() {
    return document.getElementById('velora-3d-viewer') || document.querySelector('model-viewer');
  }

  function notifyLoaded() {
    if (window.Velora3D) window.Velora3D.postMessage('model-loaded');
    if (window.veloraPendingColor) window.veloraSetColor(window.veloraPendingColor);
  }

  function applyColor(hex) {
    var element = viewer();
    if (!element || !element.model || !element.model.materials) return false;
    var rgb = factor(hex);
    var changed = false;
    element.model.materials.forEach(function (material) {
      var name = String(material.name || '');
      if (name.indexOf('MAT_Frame_Paint') === -1) return;
      var pbr = material.pbrMetallicRoughness;
      if (pbr && typeof pbr.setBaseColorFactor === 'function') {
        pbr.setBaseColorFactor(rgb);
        changed = true;
      } else if (material.color && typeof material.color.setRGB === 'function') {
        material.color.setRGB(rgb[0], rgb[1], rgb[2]);
        changed = true;
      }
    });
    if (changed && element.model.removeHotspot) {
      element.requestRender = element.requestRender || function () {};
      element.requestRender();
    }
    return changed;
  }

  window.veloraSetColor = function (hex) {
    window.veloraPendingColor = hex;
    if (!applyColor(hex)) {
      var element = viewer();
      if (element) {
        element.addEventListener('load', function () { applyColor(hex); }, { once: true });
      }
    }
  };

  function watch() {
    var element = viewer();
    if (!element) return;
    element.addEventListener('load', notifyLoaded, { once: true });
    if (element.loaded) notifyLoaded();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', watch, { once: true });
  } else {
    watch();
  }
})();
''';

  @override
  void initState() {
    super.initState();
    _loaderTimeout = Timer(const Duration(seconds: 6), () {
      if (mounted && !_modelReady) setState(() => _modelReady = true);
    });
  }

  @override
  void dispose() {
    _loaderTimeout?.cancel();
    super.dispose();
  }

  void _onControllerReady(WebViewController controller) {
    _controller = controller;
    final color = _selectedColor;
    if (color != null) unawaited(_pushColor(color));
  }

  Future<void> _pushColor(String color) async {
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.runJavaScript(
        'window.veloraPendingColor = "$color"; window.veloraSetColor("$color");',
      );
    } catch (_) {
      // The viewer falls back to the bundled default paint when JS is unavailable.
    }
  }

  void _selectColor(String color) {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _selectedColor = color);
    unawaited(_pushColor(color));
  }

  void _onChannelMessage(String message) {
    if (message != 'model-loaded' || !mounted) return;
    setState(() => _modelReady = true);
    _loaderTimeout?.cancel();
    final color = _selectedColor;
    if (color != null) unawaited(_pushColor(color));
  }

  @override
  Widget build(BuildContext context) {
    final asyncBike = ref.watch(bikeDetailProvider(widget.bikeId));
    final reduced = MotionUtils.reduced(context);

    return Scaffold(
      body: Stack(
        children: <Widget>[
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    AppColors.midnight,
                    Color(0xFF151529),
                    AppColors.midnight,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          asyncBike.when(
            data: (bike) {
              _selectedColor ??= bike.palette.first;
              return CustomScrollView(
                slivers: <Widget>[
                  SliverAppBar(
                    expandedHeight: 390,
                    pinned: true,
                    backgroundColor: AppColors.midnight,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 72, 16, 14),
                        child: GlassCard(
                          padding: EdgeInsets.zero,
                          glowColor: ColorUtils.fromHex(_selectedColor)
                              .withValues(alpha: 0.35),
                          child: Stack(
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(28),
                                child: ModelViewer(
                                  src: bike.modelAsset,
                                  id: 'velora-3d-viewer',
                                  alt: 'Interactive 3D model of ${bike.name}',
                                  backgroundColor: const Color(0x000B0B14),
                                  cameraControls: true,
                                  autoRotate: !reduced,
                                  autoRotateDelay: 1200,
                                  rotationPerSecond: '18deg',
                                  environmentImage: 'neutral',
                                  shadowIntensity: 0.55,
                                  shadowSoftness: 0.8,
                                  interactionPrompt: InteractionPrompt.none,
                                  disablePan: true,
                                  relatedJs: _colorBridgeJs,
                                  debugLogging: false,
                                  javascriptChannels: <JavascriptChannel>{
                                    JavascriptChannel(
                                      'Velora3D',
                                      onMessageReceived: (message) =>
                                          _onChannelMessage(message.message),
                                    ),
                                  },
                                  onWebViewCreated: _onControllerReady,
                                ),
                              ),
                              if (!_modelReady)
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: Center(
                                      child: Lottie.asset(
                                        'assets/lottie/pulse.json',
                                        width: 96,
                                        height: 96,
                                        repeat: true,
                                      ),
                                    ),
                                  ),
                                ),
                              Positioned(
                                left: 14,
                                top: 14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.midnight.withValues(
                                      alpha: 0.7,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '3D LIVE VIEW',
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: AppColors.lime,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.2,
                                        ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 12, 22, 140),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  bike.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall,
                                ),
                              ),
                              _AvailabilityBadge(available: bike.isAvailable),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            bike.bikeType.label,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: ColorUtils.fromHex(_selectedColor),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                ),
                          ),
                          if (bike.description != null &&
                              bike.description!.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 14),
                            Text(
                              bike.description!,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textMuted,
                                    height: 1.55,
                                  ),
                            ),
                          ],
                          const SizedBox(height: 26),
                          Text(
                            'Paint finish',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              for (final color in bike.palette)
                                Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: GestureDetector(
                                    onTap: () => _selectColor(color),
                                    child: AnimatedContainer(
                                      duration: reduced
                                          ? Duration.zero
                                          : const Duration(milliseconds: 220),
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: ColorUtils.fromHex(color),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: _selectedColor == color
                                              ? Colors.white
                                              : Colors.transparent,
                                          width: 2,
                                        ),
                                        boxShadow: <BoxShadow>[
                                          if (_selectedColor == color)
                                            BoxShadow(
                                              color: ColorUtils.fromHex(color)
                                                  .withValues(alpha: 0.5),
                                              blurRadius: 18,
                                              spreadRadius: -4,
                                            ),
                                        ],
                                      ),
                                      child: _selectedColor == color
                                          ? const Icon(
                                              Icons.check,
                                              color: AppColors.midnight,
                                              size: 20,
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 26),
                          Text(
                            'Specifications',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          if (bike.specs.isEmpty)
                            Text(
                              'Specs are not published for this bike.',
                              style: Theme.of(context).textTheme.bodySmall,
                            )
                          else
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: <Widget>[
                                for (final entry in bike.specs.entries)
                                  _SpecChip(
                                    label: entry.key,
                                    value: entry.value,
                                  ),
                              ],
                            ),
                          const SizedBox(height: 26),
                          GlassCard(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: _PriceBlock(
                                    label: 'Per hour',
                                    value: PriceUtils.format(bike.pricePerHour),
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 38,
                                  color: const Color(0x33FFFFFF),
                                ),
                                Expanded(
                                  child: _PriceBlock(
                                    label: 'Per day',
                                    value: PriceUtils.format(bike.pricePerDay),
                                    accent: AppColors.aqua,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: reduced ? Duration.zero : 320.ms);
            },
            loading: () => const Padding(
              padding: EdgeInsets.fromLTRB(22, 100, 22, 40),
              child: Column(
                children: <Widget>[
                  ShimmerBox(width: double.infinity, height: 340, radius: 28),
                  SizedBox(height: 20),
                  ShimmerBox(width: double.infinity, height: 40),
                  SizedBox(height: 12),
                  ShimmerBox(width: double.infinity, height: 120),
                ],
              ),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.fromLTRB(22, 100, 22, 40),
              child: ErrorState(
                message: error.toString(),
                onRetry: () =>
                    ref.invalidate(bikeDetailProvider(widget.bikeId)),
              ),
            ),
          ),
          if (asyncBike.hasValue)
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0x33FFFFFF)),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'From ${PriceUtils.format(asyncBike.value!.pricePerHour)}/h',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(color: AppColors.lime),
                            ),
                            Text(
                              'No payment required to reserve',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => context.go('/book/${widget.bikeId}'),
                        icon: const Icon(
                          Icons.calendar_month_outlined,
                          size: 18,
                        ),
                        label: const Text('Book now'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.lime,
                          foregroundColor: AppColors.midnight,
                          minimumSize: const Size(150, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  const _AvailabilityBadge({required this.available});

  final bool available;

  @override
  Widget build(BuildContext context) {
    final color = available ? AppColors.success : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        available ? 'Available' : 'Maintenance',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SpecChip extends StatelessWidget {
  const _SpecChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x22FFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _PriceBlock extends StatelessWidget {
  const _PriceBlock({
    required this.label,
    required this.value,
    this.accent = AppColors.lime,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: accent),
        ),
      ],
    );
  }
}
