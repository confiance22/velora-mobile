import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/theme/app_shadows.dart';
import 'package:velora_app/core/theme/theme_extension.dart';
import 'package:velora_app/core/utils/color_utils.dart';
import 'package:velora_app/core/utils/motion.dart';
import 'package:velora_app/core/widgets/app_shell.dart';
import 'package:velora_app/core/widgets/bike_card.dart';
import 'package:velora_app/core/widgets/bike_image.dart';
import 'package:velora_app/core/widgets/empty_state.dart';
import 'package:velora_app/core/widgets/error_state.dart';
import 'package:velora_app/core/widgets/floating_nav_bar.dart';
import 'package:velora_app/core/widgets/price_tag.dart';
import 'package:velora_app/core/widgets/section_header.dart';
import 'package:velora_app/core/widgets/segmented_control.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/core/widgets/vel_button.dart';
import 'package:velora_app/core/widgets/vel_card.dart';
import 'package:velora_app/core/widgets/vel_chip.dart';
import 'package:velora_app/core/widgets/vel_sheet.dart';
import 'package:velora_app/core/widgets/vel_text_field.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';
import 'package:velora_app/features/fleet/domain/models/bike_filters.dart';
import 'package:velora_app/features/fleet/domain/models/bike_type.dart';
import 'package:velora_app/features/fleet/presentation/providers/fleet_providers.dart';

class FleetScreen extends ConsumerStatefulWidget {
  const FleetScreen({super.key});

  @override
  ConsumerState<FleetScreen> createState() => _FleetScreenState();
}

class _FleetScreenState extends ConsumerState<FleetScreen> {
  final TextEditingController _search = TextEditingController();
  Timer? _debounce;
  bool _listView = false;

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(bikeFiltersProvider).search;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _navigate(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/fleet');
      case 2:
        context.go('/rentals');
      case 3:
        context.go('/profile');
    }
  }

  void _setSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 320), () {
      if (!mounted) return;
      final current = ref.read(bikeFiltersProvider);
      ref.read(bikeFiltersProvider.notifier).state = current.copyWith(
        search: value,
        page: 0,
      );
    });
  }

  Future<void> _openFilters(double maxPrice) async {
    final result = await showVelSheet<BikeFilters>(
      context: context,
      builder: (_) => FleetFilterSheet(
        initial: ref.read(bikeFiltersProvider),
        maxPrice: maxPrice < 10 ? 200 : maxPrice,
      ),
    );
    if (result != null && mounted) {
      ref.read(bikeFiltersProvider.notifier).state = result.copyWith(page: 0);
      setState(() => _search.text = result.search);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = ref.watch(bikeFiltersProvider);
    final effectiveFilters = filters.copyWith(size: 50);
    final bikes = ref.watch(bikesProvider(effectiveFilters));
    final velora = Theme.of(context).velora;

    return AppShell(
      navIndex: 1,
      onNavTap: (index) => _navigate(index, context),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const Overline('THE COLLECTION'),
                    const SizedBox(height: 8),
                    Text(
                      'Explore the fleet',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'City, mountain and electric — ready when you are.',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: velora.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    VelTextField(
                      label: 'Search bikes',
                      controller: _search,
                      prefixIcon: PhosphorIconsRegular.magnifyingGlass,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.search,
                      onChanged: _setSearch,
                      onSubmitted: (_) => FocusScope.of(context).unfocus(),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: VelSegmentedControl(
                        semanticLabel: 'Filter bikes by type',
                        labels: <String>[
                          'All',
                          for (final type in BikeType.values) type.label,
                        ],
                        selectedIndex: filters.type == null
                            ? 0
                            : BikeType.values.indexOf(filters.type!) + 1,
                        onChanged: (index) {
                          ref.read(bikeFiltersProvider.notifier).state =
                              index == 0
                              ? filters.copyWith(clearType: true, page: 0)
                              : filters.copyWith(
                                  type: BikeType.values[index - 1],
                                  page: 0,
                                );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    _FilterButton(
                      active:
                          filters.availableOnly ||
                          filters.minPrice != null ||
                          filters.maxPrice != null ||
                          filters.color != null,
                      onTap: () => _openFilters(
                        bikes.value?.content
                                .map((bike) => bike.pricePerDay)
                                .fold<double>(
                                  0,
                                  (double max, double value) =>
                                      value > max ? value : max,
                                ) ??
                            200,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (filters.availableOnly ||
                filters.minPrice != null ||
                filters.maxPrice != null ||
                filters.color != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Wrap(
                    spacing: 8,
                    children: <Widget>[
                      if (filters.availableOnly)
                        _ActiveFilter(
                          label: 'Available',
                          onClear: () =>
                              ref
                                  .read(bikeFiltersProvider.notifier)
                                  .state = filters.copyWith(
                                availableOnly: false,
                                page: 0,
                              ),
                        ),
                      if (filters.minPrice != null || filters.maxPrice != null)
                        _ActiveFilter(
                          label:
                              '\$${filters.minPrice?.toStringAsFixed(0) ?? '0'}'
                              '–\$${filters.maxPrice?.toStringAsFixed(0) ?? '∞'}',
                          onClear: () =>
                              ref
                                  .read(bikeFiltersProvider.notifier)
                                  .state = filters.copyWith(
                                clearMinPrice: true,
                                clearMaxPrice: true,
                                page: 0,
                              ),
                        ),
                      if (filters.color != null)
                        _ActiveFilter(
                          label: 'Colour ${filters.color}',
                          onClear: () =>
                              ref.read(bikeFiltersProvider.notifier).state =
                                  filters.copyWith(clearColor: true, page: 0),
                        ),
                    ],
                  ),
                ),
              ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: bikes.when(
                        data: (page) => Text(
                          '${page.content.length} ${page.content.length == 1 ? 'bike' : 'bikes'} available',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: velora.textSecondary),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, _) => const SizedBox.shrink(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _LayoutToggle(
                      list: _listView,
                      onChanged: (value) => setState(() => _listView = value),
                    ),
                  ],
                ),
              ),
            ),
            bikes.when(
              data: (page) {
                if (page.content.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 40, 20, 110),
                      child: EmptyState(
                        icon: PhosphorIconsRegular.magnifyingGlass,
                        title: 'No bikes found',
                        message: 'Try a different type, price range, or search term.',
                        actionLabel: 'Clear filters',
                        onAction: () {
                          _search.clear();
                          ref.read(bikeFiltersProvider.notifier).state =
                              const BikeFilters();
                        },
                      ),
                    ),
                  );
                }
                if (_listView) {
                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      14,
                      20,
                      FloatingNavBar.clearance(context) + 16,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final bike = page.content[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _FleetListTile(
                              bike: bike,
                              onTap: () => context.go('/bike/${bike.id}'),
                            ),
                          );
                        },
                        childCount: page.content.length,
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    14,
                    20,
                    FloatingNavBar.clearance(context) + 36,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 24,
                          childAspectRatio: 0.72,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Transform.translate(
                        offset: Offset(0, index.isOdd ? 14 : 0),
                        child: BikeCard(
                          bike: page.content[index],
                          index: index,
                          compact: true,
                          onTap: () =>
                              context.go('/bike/${page.content[index].id}'),
                        ),
                      ),
                      childCount: page.content.length,
                    ),
                  ),
                );
              },
              loading: () => SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, index) => const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: ShimmerBox(width: double.infinity, height: 150),
                    ),
                    childCount: 6,
                  ),
                ),
              ),
              error: (error, _) => SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 30, 20, 110),
                  child: ErrorState(
                    message: error.toString(),
                    onRetry: () => ref.invalidate(bikesProvider),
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

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Semantics(
      button: true,
      label: 'Open filters',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: velora.surfaceColor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: active ? velora.accentStrong : velora.borderColor,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Icon(
                  PhosphorIconsRegular.slidersHorizontal,
                  size: 18,
                  color: active ? velora.accentStrong : velora.textPrimary,
                ),
                if (active)
                  Positioned(
                    top: 11,
                    right: 11,
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.sky500,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LayoutToggle extends StatelessWidget {
  const _LayoutToggle({required this.list, required this.onChanged});

  final bool list;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return Container(
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: velora.surfaceColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: velora.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _LayoutGlyph(
            active: !list,
            list: false,
            onTap: () => onChanged(false),
          ),
          _LayoutGlyph(active: list, list: true, onTap: () => onChanged(true)),
        ],
      ),
    );
  }
}

class _LayoutGlyph extends StatelessWidget {
  const _LayoutGlyph({
    required this.active,
    required this.list,
    required this.onTap,
  });

  final bool active;
  final bool list;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final dark = velora.isDark;
    return Semantics(
      button: true,
      selected: active,
      label: list ? 'List view' : 'Grid view',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: VelMotion.duration(context, VelMotion.fast),
          curve: VelMotion.curve,
          width: 34,
          height: 32,
          decoration: BoxDecoration(
            color: active ? (dark ? AppColors.sky400 : AppColors.ink) : null,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Center(
            child: CustomPaint(
              size: const Size(15, 15),
              painter: _GlyphPainter(
                list: list,
                color: active
                    ? (dark ? AppColors.ink : AppColors.white)
                    : velora.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter({required this.list, required this.color});

  final bool list;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (list) {
      for (var i = 0; i < 3; i++) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(0, i * 6, size.width, 3),
          const Radius.circular(1.5),
        );
        canvas.drawRRect(rect, paint);
      }
      return;
    }
    const gap = 3.0;
    final side = (size.width - gap) / 2;
    for (var x = 0; x < 2; x++) {
      for (var y = 0; y < 2; y++) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x * (side + gap), y * (side + gap), side, side),
          const Radius.circular(1.6),
        );
        canvas.drawRRect(rect, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) {
    return oldDelegate.list != list || oldDelegate.color != color;
  }
}

class _FleetListTile extends StatelessWidget {
  const _FleetListTile({required this.bike, required this.onTap});

  final Bike bike;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final theme = Theme.of(context);
    return VelPressable(
      onTap: onTap,
      radius: 28,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: velora.surfaceColor,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: velora.borderColor),
          boxShadow: VelShadows.card,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 112,
              height: 92,
              decoration: BoxDecoration(
                color: velora.accentSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: BikeImage(
                bike: bike,
                padding: const EdgeInsets.all(4),
                glow: false,
                shadow: false,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: velora.accentSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          bike.bikeType.label.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: velora.accentStrong,
                            fontSize: 8.5,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (!bike.isAvailable)
                        const StatusPill(
                          label: 'RENTED',
                          tone: StatusTone.danger,
                          dense: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    bike.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      PriceTag(
                        amount: bike.pricePerHour,
                        unit: '/h',
                        size: 18,
                      ),
                      const Spacer(),
                      Icon(
                        PhosphorIconsRegular.caretRight,
                        size: 13,
                        color: velora.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveFilter extends StatelessWidget {
  const _ActiveFilter({required this.label, required this.onClear});

  final String label;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return VelChip(label: label, icon: PhosphorIconsRegular.x, onTap: onClear);
  }
}

class FleetFilterSheet extends StatefulWidget {
  const FleetFilterSheet({
    super.key,
    required this.initial,
    required this.maxPrice,
  });

  final BikeFilters initial;
  final double maxPrice;

  @override
  State<FleetFilterSheet> createState() => _FleetFilterSheetState();
}

class _FleetFilterSheetState extends State<FleetFilterSheet> {
  late BikeType? _type;
  late bool _availableOnly;
  late RangeValues _price;
  late String? _color;
  late TextEditingController _search;

  static const List<String> _colors = <String>[
    '#5CC8FF',
    '#2CA9F0',
    '#0C86CC',
    '#F3F9FF',
    '#FFFFFF',
    '#05080B',
  ];

  @override
  void initState() {
    super.initState();
    _type = widget.initial.type;
    _availableOnly = widget.initial.availableOnly;
    final double upper = widget.maxPrice > 0 ? widget.maxPrice : 200;
    _price = RangeValues(
      widget.initial.minPrice ?? 0,
      (widget.initial.maxPrice ?? upper).clamp(0, upper).toDouble(),
    );
    _color = widget.initial.color;
    _search = TextEditingController(text: widget.initial.search);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    final double upper = widget.maxPrice > 0 ? widget.maxPrice : 200;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Filters',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            VelGlassIconButton(
              icon: PhosphorIconsRegular.x,
              tooltip: 'Close',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
        const SizedBox(height: 22),
        VelTextField(
          label: 'Search',
          controller: _search,
          prefixIcon: PhosphorIconsRegular.magnifyingGlass,
        ),
        const SizedBox(height: 24),
        const Overline('BIKE TYPE'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            VelChip(
              label: 'All',
              selected: _type == null,
              onTap: () => setState(() => _type = null),
            ),
            for (final type in BikeType.values)
              VelChip(
                label: type.label,
                selected: _type == type,
                onTap: () => setState(() => _type = type),
              ),
          ],
        ),
        const SizedBox(height: 26),
        const Overline('DAILY PRICE'),
        const SizedBox(height: 6),
        RangeSlider(
          values: _price,
          min: 0,
          max: upper,
          divisions: upper > 0 ? 40 : null,
          activeColor: velora.accentStrong,
          labels: RangeLabels(
            '\$${_price.start.round()}',
            '\$${_price.end.round()}',
          ),
          onChanged: (values) => setState(() => _price = values),
        ),
        const SizedBox(height: 22),
        const Overline('COLOUR'),
        const SizedBox(height: 14),
        Wrap(
          spacing: 14,
          children: <Widget>[
            for (final color in _colors)
              GestureDetector(
                onTap: () =>
                    setState(() => _color = _color == color ? null : color),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ColorUtils.fromHex(color),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _color == color
                          ? velora.accentStrong
                          : velora.borderColor,
                      width: _color == color ? 2.5 : 1,
                    ),
                    boxShadow: _color == color
                        ? <BoxShadow>[
                            BoxShadow(
                              color: velora.accentColor.withValues(alpha: 0.3),
                              blurRadius: 14,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 22),
        _FilterToggle(
          label: 'Available only',
          subtitle: 'Hide bikes that are currently rented',
          value: _availableOnly,
          onChanged: (value) => setState(() => _availableOnly = value),
        ),
        const SizedBox(height: 26),
        Row(
          children: <Widget>[
            Expanded(
              child: VelButton(
                label: 'Reset',
                style: VelButtonStyle.secondary,
                onPressed: () => Navigator.pop(context, const BikeFilters()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: VelButton(
                label: 'Apply filters',
                onPressed: () => Navigator.pop(
                  context,
                  BikeFilters(
                    type: _type,
                    search: _search.text.trim(),
                    minPrice: _price.start > 0 ? _price.start : null,
                    maxPrice: _price.end < upper ? _price.end : null,
                    color: _color,
                    availableOnly: _availableOnly,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterToggle extends StatelessWidget {
  const _FilterToggle({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final velora = Theme.of(context).velora;
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(label, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: velora.textSecondary),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              activeTrackColor: velora.accentStrong,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
