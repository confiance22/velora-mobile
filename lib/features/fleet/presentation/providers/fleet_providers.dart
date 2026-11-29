import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:velora_app/core/providers/app_providers.dart';
import 'package:velora_app/features/fleet/data/repositories/fleet_repository_impl.dart';
import 'package:velora_app/features/fleet/domain/models/availability.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';
import 'package:velora_app/features/fleet/domain/models/bike_filters.dart';
import 'package:velora_app/features/fleet/domain/models/paged_bikes.dart';
import 'package:velora_app/features/fleet/domain/repositories/fleet_repository.dart';

final fleetRepositoryProvider = Provider<FleetRepository>((ref) {
  return FleetRepositoryImpl(ref.read(apiClientProvider));
});

final bikeFiltersProvider = StateProvider<BikeFilters>(
  (ref) => const BikeFilters(),
);

final bikesProvider = FutureProvider.family<PagedBikes, BikeFilters>((
  ref,
  filters,
) {
  return ref.read(fleetRepositoryProvider).bikes(filters);
});

final bikeDetailProvider = FutureProvider.family<Bike, int>((ref, id) {
  return ref.read(fleetRepositoryProvider).bike(id);
});

class AvailabilityArgs {
  const AvailabilityArgs({
    required this.bikeId,
    required this.from,
    required this.to,
  });

  final int bikeId;
  final DateTime from;
  final DateTime to;

  @override
  bool operator ==(Object other) =>
      other is AvailabilityArgs &&
      other.bikeId == bikeId &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => Object.hash(bikeId, from, to);
}

final availabilityProvider =
    FutureProvider.family<Availability, AvailabilityArgs>((ref, args) {
      return ref
          .read(fleetRepositoryProvider)
          .availability(args.bikeId, args.from, args.to);
    });
