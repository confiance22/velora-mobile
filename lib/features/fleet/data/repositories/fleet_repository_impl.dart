import 'package:velora_app/core/network/api_client.dart';
import 'package:velora_app/core/utils/date_utils.dart';
import 'package:velora_app/features/fleet/domain/models/availability.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';
import 'package:velora_app/features/fleet/domain/models/bike_filters.dart';
import 'package:velora_app/features/fleet/domain/models/paged_bikes.dart';
import 'package:velora_app/features/fleet/domain/repositories/fleet_repository.dart';

class FleetRepositoryImpl implements FleetRepository {
  FleetRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<PagedBikes> bikes(BikeFilters filters) async {
    final response = await _api.get<Map<String, dynamic>>(
      '/bikes',
      queryParameters: filters.toQuery(),
    );
    final paged = PagedBikes.fromJson(response);
    final term = filters.search.trim().toLowerCase();
    if (term.isEmpty) return paged;

    final matches = paged.content
        .where((bike) {
          return bike.name.toLowerCase().contains(term) ||
              (bike.description ?? '').toLowerCase().contains(term) ||
              bike.bikeType.label.toLowerCase().contains(term);
        })
        .toList(growable: false);

    return paged.copyWith(
      content: matches,
      numberOfElements: matches.length,
      empty: matches.isEmpty,
    );
  }

  @override
  Future<Bike> bike(int id) async {
    final response = await _api.get<Map<String, dynamic>>('/bikes/$id');
    return Bike.fromJson(response);
  }

  @override
  Future<Availability> availability(
    int bikeId,
    DateTime from,
    DateTime to,
  ) async {
    final response = await _api.get<Map<String, dynamic>>(
      '/bikes/$bikeId/availability',
      queryParameters: <String, dynamic>{
        'from': DateUtilsX.toApi(from),
        'to': DateUtilsX.toApi(to),
      },
    );
    return Availability.fromJson(response);
  }
}
