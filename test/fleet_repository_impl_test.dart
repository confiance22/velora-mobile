// Uses flutter_test, available through the existing flutter_test dev dependency.
// No mockito/mocktail dev dependency is required: ApiClient is implemented by a
// hand-written fake below, so no generated mocks are involved.

import 'package:flutter_test/flutter_test.dart';
import 'package:velora_app/core/network/api_client.dart';
import 'package:velora_app/features/fleet/data/repositories/fleet_repository_impl.dart';
import 'package:velora_app/features/fleet/domain/models/bike.dart';
import 'package:velora_app/features/fleet/domain/models/bike_filters.dart';

typedef _ResponseBuilder = Object? Function(
  String path,
  Map<String, dynamic>? query,
);

class FakeApiClient implements ApiClient {
  FakeApiClient(this._responseBuilder);

  final _ResponseBuilder _responseBuilder;

  String? method;
  String? path;
  Map<String, dynamic>? query;

  @override
  Future<T> get<T>(String path, {Map<String, dynamic>? queryParameters}) async {
    method = 'get';
    this.path = path;
    query = queryParameters;
    return _responseBuilder(path, queryParameters) as T;
  }

  @override
  Future<T> post<T>(String path, {Object? data}) async {
    throw UnimplementedError('FleetRepositoryImpl does not call post');
  }

  @override
  Future<T> patch<T>(String path, {Object? data}) async {
    throw UnimplementedError('FleetRepositoryImpl does not call patch');
  }
}

Map<String, dynamic> _bikeJson(
  int id,
  String name,
  String type, {
  String? description,
}) {
  return <String, dynamic>{
    'id': id,
    'name': name,
    'type': type,
    'description': ?description,
    'pricePerHour': 10.0,
    'pricePerDay': 50.0,
  };
}

Map<String, dynamic> _pagedJson(List<Map<String, dynamic>> content) {
  return <String, dynamic>{
    'content': content,
    'number': 0,
    'size': 12,
    'totalElements': content.length,
    'totalPages': 1,
    'numberOfElements': content.length,
    'first': true,
    'last': true,
    'empty': content.isEmpty,
  };
}

void main() {
  late List<Map<String, dynamic>> catalog;
  late FakeApiClient api;
  late FleetRepositoryImpl repository;

  setUp(() {
    catalog = <Map<String, dynamic>>[
      _bikeJson(
        1,
        'City Cruiser',
        'CITY',
        description: 'Light commuter for daily rides',
      ),
      _bikeJson(
        2,
        'Mountain Pro',
        'MOUNTAIN',
        description: 'Trail ready with knobby tires',
      ),
      _bikeJson(3, 'Electric Glide', 'ELECTRIC'),
    ];

    api = FakeApiClient((String path, Map<String, dynamic>? queryParameters) {
      if (path == '/bikes') {
        return _pagedJson(catalog);
      }
      if (path.startsWith('/bikes/') && path.endsWith('/availability')) {
        return <String, dynamic>{
          'bikeId': 7,
          'from': '2026-03-08T09:00:00',
          'to': '2026-03-08T12:00:00',
          'available': true,
          'conflicts': <dynamic>[],
        };
      }
      final int? id = int.tryParse(path.replaceFirst('/bikes/', ''));
      return catalog.firstWhere(
        (Map<String, dynamic> bike) => bike['id'] == id,
        orElse: () => _bikeJson(0, 'Unknown', 'CITY'),
      );
    });

    repository = FleetRepositoryImpl(api);
  });

  group('FleetRepositoryImpl.bikes', () {
    test(
      'forwards filter query parameters and keeps unfiltered results',
      () async {
        const BikeFilters filters = BikeFilters(
          search: '   ',
          availableOnly: true,
          page: 2,
          size: 5,
        );

        final result = await repository.bikes(filters);

        expect(api.method, 'get');
        expect(api.path, '/bikes');
        expect(api.query, filters.toQuery());
        expect(result.content.map((bike) => bike.name).toList(), <String>[
          'City Cruiser',
          'Mountain Pro',
          'Electric Glide',
        ]);
        expect(result.numberOfElements, 3);
        expect(result.empty, isFalse);
      },
    );

    test('filters locally by name, description and type label', () async {
      final byName = await repository.bikes(const BikeFilters(search: 'mount'));
      expect(byName.content.map((bike) => bike.id).toList(), <int>[2]);
      expect(byName.numberOfElements, 1);
      expect(byName.empty, isFalse);

      final byDescription = await repository.bikes(
        const BikeFilters(search: 'TRAIL'),
      );
      expect(byDescription.content.map((bike) => bike.id).toList(), <int>[2]);

      final byTypeLabel = await repository.bikes(
        const BikeFilters(search: '  electric  '),
      );
      expect(byTypeLabel.content.map((bike) => bike.id).toList(), <int>[3]);

      final byMixedCaseName = await repository.bikes(
        const BikeFilters(search: 'CITY'),
      );
      expect(byMixedCaseName.content.map((bike) => bike.id).toList(), <int>[1]);
    });

    test('returns an empty page when nothing matches the search', () async {
      final result = await repository.bikes(
        const BikeFilters(search: 'no such bike'),
      );

      expect(result.content, isEmpty);
      expect(result.numberOfElements, 0);
      expect(result.empty, isTrue);
    });
  });

  group('FleetRepositoryImpl.bike', () {
    test('requests the detail path and parses the response', () async {
      final bike = await repository.bike(2);

      expect(api.method, 'get');
      expect(api.path, '/bikes/2');
      expect(api.query, isNull);
      expect(bike.name, 'Mountain Pro');
      expect(bike.pricePerHour, 10.0);
      expect(bike.bikeType.label, 'Mountain');
    });
  });

  group('FleetRepositoryImpl.availability', () {
    test('formats the time range and parses the response', () async {
      final DateTime from = DateTime(2026, 3, 8, 9);
      final DateTime to = DateTime(2026, 3, 8, 12);

      final availability = await repository.availability(7, from, to);

      expect(api.method, 'get');
      expect(api.path, '/bikes/7/availability');
      expect(api.query, <String, dynamic>{
        'from': '2026-03-08T09:00:00',
        'to': '2026-03-08T12:00:00',
      });
      expect(availability.bikeId, 7);
      expect(availability.available, isTrue);
      expect(availability.conflicts, isEmpty);
    });
  });
}
