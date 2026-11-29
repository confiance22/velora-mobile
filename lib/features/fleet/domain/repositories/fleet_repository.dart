import 'package:velora_app/features/fleet/domain/models/availability.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';
import 'package:velora_app/features/fleet/domain/models/bike_filters.dart';
import 'package:velora_app/features/fleet/domain/models/paged_bikes.dart';

abstract class FleetRepository {
  Future<PagedBikes> bikes(BikeFilters filters);

  Future<Bike> bike(int id);

  Future<Availability> availability(int bikeId, DateTime from, DateTime to);
}
