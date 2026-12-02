import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/bike_art.dart';
import 'package:velora_app/core/utils/color_utils.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/bike_image.dart';
import 'package:velora_app/core/widgets/error_state.dart';
import 'package:velora_app/core/widgets/price_tag.dart';
import 'package:velora_app/core/widgets/section_header.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/core/widgets/spec_tile.dart';
import 'package:velora_app/core/widgets/vel_button.dart';
import 'package:velora_app/core/widgets/vel_card.dart';
import 'package:velora_app/core/widgets/vel_chip.dart';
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
  bool _viewerFailed = false;
  Timer? _loaderTimeout;

  /// Recolours the factory paint material in the bundled GLB and animates the
  /// transition. The bridge is intentionally defensive: if a browser build
  /// lacks one of the three.js setters the next one is tried.
  static const String _colorBridgeJs = r'''
(function () {
  function cleanHex(hex) {
    var value = String(hex || '#5CC8FF').replace('#', '');
    if (value.length === 8) value = value.substring(0, 6);
    if (value.length !== 6) value = '5CC8FF';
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
    return document.getElementById('velora-3d-viewer') ||
      document.querySelector('model-viewer');
  }

  function paintMaterials() {
    var element = viewer();
    if (!element || !element.model || !element.model.materials) return [];
    return element.model.materials.filter(function (material) {
      return String(material.name || '').indexOf('MAT_Frame_Paint') !== -1;
    });
  }

  function render(element) {
    if (element && typeof element.requestRender === 'function') {
      element.requestRender();
    }
  }

  function setFactor(material, rgb) {
    var pbr = material.pbrMetallicRoughness;
    if (pbr && typeof pbr.setBaseColorFactor === 'function') {
      pbr.setBaseColorFactor(rgb);
      return true;
    }
    if (material.color && typeof material.color.setRGB === 'function') {
      material.color.setRGB(rgb[0], rgb[1], rgb[2]);
      return true;
    }
    if (pbr && pbr.color && typeof pbr.color.set === 'function') {
      pbr.color.set(rgb[0], rgb[1], rgb[2]);
      return true;
    }
    return false;
  }

  function currentFactor(material) {
    var pbr = material.pbrMetallicRoughness;
    if (pbr && pbr.baseColorFactor && pbr.baseColorFactor.length >= 3) {
      return [pbr.baseColorFactor[0], pbr.baseColorFactor[1], pbr.baseColorFactor[2]];
    }
    if (material.color) return [material.color.r, material.color.g, material.color.b];
    return null;
  }

  function applyColor(hex, animate) {
    var element = viewer();
    var materials = paintMaterials();
    if (!element || materials.length === 0) return false;
    var target = factor(hex);
    if (!animate) {
      materials.forEach(function (material) { setFactor(material, target); });
      render(element);
      return true;
    }
    var starts = materials.map(function (material) {
      return currentFactor(material) || target;
    });
    var steps = 12;
    var step = 0;
    function tick() {
      var t = ++step / steps;
      var eased = 1 - Math.pow(1 - t, 3);
      materials.forEach(function (material, index) {
        var from = starts[index];
        setFactor(material, [
          from[0] + (target[0] - from[0]) * eased,
          from[1] + (target[1] - from[1]) * eased,
          from[2] + (target[2] - from[2]) * eased,
          1
        ]);
      });
      render(element);
      if (step < steps) requestAnimationFrame(tick);
    }
    requestAnimationFrame(tick);
    return true;
  }

  function notifyLoaded() {
    if (window.Velora3D) window.Velora3D.postMessage('model-loaded');
    if (window.veloraPendingColor) applyColor(window.veloraPendingColor, false);
  }

  window.veloraSetColor = function (hex) {
    window.veloraPendingColor = hex;
    if (!applyColor(hex, true)) {
      var element = viewer();
      if (element) {
        element.addEventListener('load', function () {
          applyColor(window.veloraPendingColor, false);
        }, { once: true });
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
    _loaderTimeout = Timer(const Duration(seconds: 7), () {
      if (!mounted || _modelReady) return;
      setState(() {
        _viewerFailed = true;
        _modelReady = true;
      });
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
    if (color != null) unawaited(_pushColor(color, animated: false));
  }

  Future<void> _pushColor(String color, {bool animated = true}) async {
    final controller = _controller;
    if (controller == null) return;
    try {
      await controller.runJavaScript(
        'window.veloraPendingColor = "$color"; '
        'window.veloraSetColor("$color", $animated);',
      );
    } catch (_) {
      // The poster and colour-matched artwork remain correct without JS.
    }
  }

  void _selectColor(String color) {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _selectedColor = color);
    unawaited(_pushColor(color));
  }

  void _onChannelMessage(String message) {
    if (message != 'model-loaded' || !mounted) return;
    setState(() {
      _modelReady = true;
      _viewerFailed = false;
    });
    _loaderTimeout?.cancel();
    final color = _selectedColor;
    if (color != null) unawaited(_pushColor(color, animated: false));
  }

  @override
  Widget build(BuildContext context) {
    final asyncBike = ref.watch(bikeDetailProvider(widget.bikeId));
    final reduced = VelMotion.reduced(context);

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.ink,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFF08121B), AppColors.ink],
          ),
        ),
        child: asyncBike.when(
          data: (bike) => _buildDetail(context, bike, reduced),
          loading: () => _buildLoading(context),
          error: (error, _) => _buildError(context, error),
        ),
      ),
    );
  }

  Widget _buildDetail(BuildContext context, Bike bike, bool reduced) {
    final selected = _selectedColor ?? bike.palette.first;
    final specs = SpecMapper.map(bike.specs);
    final colourSpecs = SpecMapper.colours(bike.specs);
    final media = MediaQuery.of(context);
    final stageHeight = (media.size.height * 0.66).clamp(440.0, 780.0);

    return Stack(
      children: <Widget>[
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: stageHeight,
          child: _ViewerStage(
            bike: bike,
            colourHex: selected,
            ready: _modelReady,
            failed: _viewerFailed,
            reduced: reduced,
            onControllerReady: _onControllerReady,
            onMessage: _onChannelMessage,
          ),
        ),
        Positioned.fill(
          child: DraggableScrollableSheet(
            initialChildSize: 0.47,
            minChildSize: 0.4,
            maxChildSize: 0.94,
            snap: true,
            snapSizes: const <double>[0.47, 0.94],
            builder: (context, controller) => _DetailSheet(
              bike: bike,
              colourHex: selected,
              entries: specs,
              colourEntries: colourSpecs,
              controller: controller,
              onColourSelected: _selectColor,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _BookingBar(
            pricePerHour: bike.pricePerHour,
            pricePerDay: bike.pricePerDay,
            available: bike.isAvailable,
            onTap: () => context.go('/book/${widget.bikeId}'),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 16, 0),
              child: Row(
                children: <Widget>[
                  VelGlassIconButton(
                    icon: PhosphorIconsRegular.arrowLeft,
                    tooltip: 'Back',
                    onPressed: () => context.pop(),
                  ),
                  const Spacer(),
                  StatusPill(
                    label: bike.isAvailable ? 'AVAILABLE' : 'UNAVAILABLE',
                    tone: bike.isAvailable
                        ? StatusTone.success
                        : StatusTone.danger,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(
      duration: reduced ? Duration.zero : VelMotion.standard,
    );
  }

  Widget _buildLoading(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            VelGlassIconButton(
              icon: PhosphorIconsRegular.arrowLeft,
              tooltip: 'Back',
              onPressed: () => context.pop(),
            ),
            const SizedBox(height: 30),
            const ShimmerBox(width: double.infinity, height: 320, radius: 32),
            const SizedBox(height: 24),
            const ShimmerBox(width: 220, height: 34),
            const SizedBox(height: 12),
            const ShimmerBox(width: double.infinity, height: 18),
            const SizedBox(height: 8),
            const ShimmerBox(width: 260, height: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            VelGlassIconButton(
              icon: PhosphorIconsRegular.arrowLeft,
              tooltip: 'Back',
              onPressed: () => context.pop(),
            ),
            const SizedBox(height: 40),
            VelCard(
              child: ErrorState(
                message: error.toString(),
                onRetry: () => ref.invalidate(bikeDetailProvider(widget.bikeId)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({
    required this.bike,
    required this.colourHex,
    required this.entries,
    required this.colourEntries,
    required this.controller,
    required this.onColourSelected,
  });

  final Bike bike;
  final String colourHex;
  final List<SpecEntry> entries;
  final List<SpecEntry> colourEntries;
  final ScrollController controller;
  final ValueChanged<String> onColourSelected;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: velora.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border(top: BorderSide(color: velora.borderColor)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.45),
            blurRadius: 40,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: ListView(
          controller: controller,
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20, 10, 20, 124 + bottomInset),
          children: <Widget>[
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: velora.borderColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: velora.accentSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    bike.bikeType.label.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: velora.accentStrong,
                      fontSize: 9,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  PhosphorIconsRegular.arrowsHorizontal,
                  size: 13,
                  color: velora.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Drag the model to rotate',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: velora.textSecondary,
                    fontSize: 9,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              bike.name,
              style: theme.textTheme.displaySmall?.copyWith(fontSize: 30),
            ),
            if (bike.description != null &&
                bike.description!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                bike.description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: velora.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 20),
            _PriceStrip(
              pricePerHour: bike.pricePerHour,
              pricePerDay: bike.pricePerDay,
            ),
            const SizedBox(height: 28),
            const SectionHeader(
              title: 'Paint finish',
              subtitle: 'Tap a finish to repaint the live model',
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: bike.palette.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final color = bike.palette[index];
                  return _ColourOption(
                    hex: color,
                    selected: colourHex.toUpperCase() == color.toUpperCase(),
                    onTap: () => onColourSelected(color),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),
            const SectionHeader(
              title: 'Specifications',
              subtitle: 'Geometry and components',
            ),
            const SizedBox(height: 14),
            SpecTileGrid(entries: entries),
            if (colourEntries.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              SpecTileGrid(entries: colourEntries),
            ],
            const SizedBox(height: 22),
            Row(
              children: <Widget>[
                Icon(
                  PhosphorIconsRegular.shieldCheck,
                  size: 15,
                  color: velora.accentStrong,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'The 3D view uses the exact geometry and paint you book.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: velora.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceStrip extends StatelessWidget {
  const _PriceStrip({required this.pricePerHour, required this.pricePerDay});

  final double pricePerHour;
  final double pricePerDay;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: velora.isDark ? velora.raisedColor : AppColors.iceTop,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: velora.borderColor),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'PER HOUR',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: velora.textSecondary,
                    fontSize: 9,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                PriceTag(amount: pricePerHour, unit: '/h', size: 22),
              ],
            ),
          ),
          Container(width: 1, height: 38, color: velora.borderColor),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'FULL DAY',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: velora.textSecondary,
                      fontSize: 9,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  PriceTag(amount: pricePerDay, unit: '/day', size: 22),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ColourOption extends StatelessWidget {
  const _ColourOption({
    required this.hex,
    required this.selected,
    required this.onTap,
  });

  final String hex;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final colour = ColorUtils.fromHex(hex, fallback: AppColors.sky400);
    final name = BikeArt.colourNameFor(hex);

    return Semantics(
      button: true,
      selected: selected,
      label: '$name paint',
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedContainer(
              duration: VelMotion.duration(context, VelMotion.fast),
              curve: VelMotion.curve,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colour,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? velora.accentStrong : velora.borderColor,
                  width: selected ? 3 : 1,
                ),
                boxShadow: selected
                    ? <BoxShadow>[
                        BoxShadow(
                          color: velora.accentColor.withValues(alpha: 0.4),
                          blurRadius: 18,
                        ),
                      ]
                    : null,
              ),
              child: selected
                  ? Icon(
                      PhosphorIconsRegular.check,
                      size: 20,
                      color: colour.computeLuminance() > 0.5
                          ? AppColors.ink
                          : AppColors.white,
                    )
                  : null,
            ),
            const SizedBox(height: 7),
            Text(
              name,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: selected ? velora.textPrimary : velora.textSecondary,
                fontSize: 9,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SpecTileGrid extends StatelessWidget {
  const SpecTileGrid({super.key, required this.entries});

  final List<SpecEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Text(
        'Specs are not published for this bike.',
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: Theme.of(context).velora.textSecondary),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 260 ? 2 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (final entry in entries)
              SizedBox(width: width, child: SpecTile(entry: entry)),
          ],
        );
      },
    );
  }
}

class _ViewerStage extends StatelessWidget {
  const _ViewerStage({
    required this.bike,
    required this.colourHex,
    required this.ready,
    required this.failed,
    required this.reduced,
    required this.onControllerReady,
    required this.onMessage,
  });

  final Bike bike;
  final String colourHex;
  final bool ready;
  final bool failed;
  final bool reduced;
  final ValueChanged<WebViewController> onControllerReady;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFF0B1A26), Color(0xFF04080C)],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Positioned(
              top: 20,
              left: -60,
              right: -60,
              bottom: 10,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      radius: 0.8,
                      colors: <Color>[
                        AppColors.sky500.withValues(alpha: 0.32),
                        AppColors.sky500.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (failed)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 92, 24, 48),
                child: BikeImage(
                  bike: bike,
                  colourHex: colourHex,
                  angle: 'front',
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 48, 0, 24),
                child: ModelViewer(
                  src: bike.modelAsset,
                  id: 'velora-3d-viewer',
                  alt: '${bike.name} interactive 3D model',
                  poster: bike.detailAsset('hero', colourHex: colourHex),
                  loading: Loading.eager,
                  reveal: Reveal.auto,
                  backgroundColor: const Color(0x00000000),
                  cameraControls: true,
                  touchAction: TouchAction.panY,
                  disablePan: true,
                  autoRotate: !reduced,
                  autoRotateDelay: 1800,
                  rotationPerSecond: '14deg',
                  cameraOrbit: '35deg 72deg 105%',
                  exposure: 1.1,
                  shadowIntensity: 1,
                  shadowSoftness: 1,
                  interactionPrompt: InteractionPrompt.none,
                  relatedJs: _BikeDetailScreenState._colorBridgeJs,
                  javascriptChannels: <JavascriptChannel>{
                    JavascriptChannel(
                      'Velora3D',
                      onMessageReceived: (message) =>
                          onMessage(message.message),
                    ),
                  },
                  onWebViewCreated: onControllerReady,
                  debugLogging: false,
                ),
              ),
            if (!ready && !failed)
              Positioned.fill(
                child: ColoredBox(
                  color: const Color(0xFF071019),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const SizedBox(
                          width: 44,
                          height: 44,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.6,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.sky400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Preparing 3D view',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 20,
              bottom: 18,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      failed
                          ? PhosphorIconsRegular.warningCircle
                          : PhosphorIconsRegular.arrowsHorizontal,
                      size: 13,
                      color: AppColors.sky400,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      failed
                          ? '3D unavailable · showing still'
                          : 'Drag to rotate · live 3D',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.72),
                        fontSize: 9,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 90,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        AppColors.ink.withValues(alpha: 0),
                        AppColors.ink.withValues(alpha: 0.75),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingBar extends StatelessWidget {
  const _BookingBar({
    required this.pricePerHour,
    required this.pricePerDay,
    required this.available,
    required this.onTap,
  });

  final double pricePerHour;
  final double pricePerDay;
  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: AppColors.white.withValues(alpha: 0.08),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.32),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: <Widget>[
                        Text(
                          '\$${pricePerHour.toStringAsFixed(0)}',
                          style: theme.textTheme.displaySmall?.copyWith(
                            color: AppColors.white,
                            fontSize: 24,
                            height: 1,
                          ),
                        ),
                        Text(
                          ' /hour',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.6),
                            fontSize: 10,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${pricePerDay.toStringAsFixed(0)} per day · '
                      '${available ? 'Ready to ride' : 'Currently rented'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: available
                            ? AppColors.sky400
                            : AppColors.white.withValues(alpha: 0.5),
                        fontSize: 9.5,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _BookCta(available: available, onTap: onTap),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookCta extends StatelessWidget {
  const _BookCta({required this.available, required this.onTap});

  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = available
        ? AppColors.ink
        : AppColors.white.withValues(alpha: 0.4);

    return Material(
      color: available
          ? AppColors.white
          : AppColors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: available
            ? () {
                unawaited(HapticFeedback.mediumImpact());
                onTap();
              }
            : null,
        borderRadius: BorderRadius.circular(999),
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  available ? 'Book now' : 'Rented',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  PhosphorIconsRegular.arrowRight,
                  size: 16,
                  color: foreground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
