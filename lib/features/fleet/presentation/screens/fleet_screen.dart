import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:velora_app/core/theme/app_colors.dart';
import 'package:velora_app/core/widgets/app_shell.dart';
import 'package:velora_app/core/widgets/bike_card.dart';
import 'package:velora_app/core/widgets/empty_state.dart';
import 'package:velora_app/core/widgets/error_state.dart';
import 'package:velora_app/core/widgets/shimmer_box.dart';
import 'package:velora_app/core/widgets/v_button.dart';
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
    setState(() => _search.text = value);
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
    final result = await showModalBottomSheet<BikeFilters>(
      context: context,
      isScrollControlled: true,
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

    return AppShell(
      navIndex: 1,
      onNavTap: (index) => _navigate(index, context),
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Explore the fleet',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'City • Mountain • Electric',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _search,
                      onChanged: _setSearch,
                      style: Theme.of(context).textTheme.bodyLarge,
                      decoration: InputDecoration(
                        hintText: 'Search bikes by name or type',
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _search.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  _search.clear();
                                  _setSearch('');
                                },
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 48,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  children: <Widget>[
                    _FilterChip(
                      label: 'All',
                      selected: filters.type == null,
                      onTap: () =>
                          ref.read(bikeFiltersProvider.notifier).state = filters
                              .copyWith(clearType: true, page: 0),
                    ),
                    for (final type in BikeType.values)
                      _FilterChip(
                        label: type.label,
                        selected: filters.type == type,
                        onTap: () =>
                            ref.read(bikeFiltersProvider.notifier).state =
                                filters.copyWith(type: type, page: 0),
                      ),
                    const SizedBox(width: 8),
                    ActionChip(
                      avatar: const Icon(Icons.tune, size: 16),
                      label: const Text('Filters'),
                      onPressed: () => _openFilters(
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
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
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
                              '\$${filters.minPrice?.toStringAsFixed(0) ?? '0'}–'
                              '\$${filters.maxPrice?.toStringAsFixed(0) ?? '∞'}',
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
                          label: 'Color ${filters.color}',
                          onClear: () =>
                              ref.read(bikeFiltersProvider.notifier).state =
                                  filters.copyWith(clearColor: true, page: 0),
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
                        icon: Icons.search_off,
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
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => BikeCard(
                        bike: page.content[index],
                        index: index,
                        compact: true,
                        onTap: () =>
                            context.go('/bike/${page.content[index].id}'),
                      ),
                      childCount: page.content.length,
                    ),
                  ),
                );
              },
              loading: () => SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        selectedColor: AppColors.accent.withValues(alpha: 0.2),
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
    return ActionChip(
      label: Text(label),
      onPressed: onClear,
      avatar: const Icon(Icons.close, size: 14),
    );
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
    '#00C46A',
    '#8ED8FF',
    '#007A46',
    '#5CE29A',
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
    final double upper = widget.maxPrice > 0 ? widget.maxPrice : 200;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 22,
          right: 22,
          top: 18,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    'Filters',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _search,
                decoration: const InputDecoration(
                  labelText: 'Search',
                  hintText: 'Bike name or type',
                  prefixIcon: Icon(Icons.search, size: 20),
                ),
              ),
              const SizedBox(height: 22),
              Text('Bike type', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _type == null,
                    onSelected: (_) => setState(() => _type = null),
                  ),
                  for (final type in BikeType.values)
                    ChoiceChip(
                      label: Text(type.label),
                      selected: _type == type,
                      onSelected: (_) => setState(() => _type = type),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Daily price',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              RangeSlider(
                values: _price,
                min: 0,
                max: upper,
                divisions: upper > 0 ? 40 : null,
                labels: RangeLabels(
                  '\$${_price.start.round()}',
                  '\$${_price.end.round()}',
                ),
                onChanged: (values) => setState(() => _price = values),
              ),
              const SizedBox(height: 12),
              Text('Color', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: <Widget>[
                  for (final color in _colors)
                    GestureDetector(
                      onTap: () => setState(
                        () => _color = _color == color ? null : color,
                      ),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Color(
                            int.parse(color.replaceFirst('#', 'FF'), radix: 16),
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _color == color
                                ? Colors.white
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Available only'),
                subtitle: const Text('Hide bikes currently in maintenance'),
                value: _availableOnly,
                onChanged: (value) => setState(() => _availableOnly = value),
              ),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  Expanded(
                    child: VButton(
                      label: 'Reset',
                      primary: false,
                      onPressed: () =>
                          Navigator.pop(context, const BikeFilters()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: VButton(
                      label: 'Apply',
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
          ),
        ),
      ),
    );
  }
}
