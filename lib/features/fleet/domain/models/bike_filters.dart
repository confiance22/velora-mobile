import 'package:velora_app/features/fleet/domain/models/bike_type.dart';

class BikeFilters {
  const BikeFilters({
    this.type,
    this.search = '',
    this.minPrice,
    this.maxPrice,
    this.color,
    this.availableOnly = false,
    this.page = 0,
    this.size = 12,
  });

  final BikeType? type;
  final String search;
  final double? minPrice;
  final double? maxPrice;
  final String? color;
  final bool availableOnly;
  final int page;
  final int size;

  BikeFilters copyWith({
    BikeType? type,
    bool clearType = false,
    String? search,
    double? minPrice,
    bool clearMinPrice = false,
    double? maxPrice,
    bool clearMaxPrice = false,
    String? color,
    bool clearColor = false,
    bool? availableOnly,
    int? page,
    int? size,
  }) {
    return BikeFilters(
      type: clearType ? null : type ?? this.type,
      search: search ?? this.search,
      minPrice: clearMinPrice ? null : minPrice ?? this.minPrice,
      maxPrice: clearMaxPrice ? null : maxPrice ?? this.maxPrice,
      color: clearColor ? null : color ?? this.color,
      availableOnly: availableOnly ?? this.availableOnly,
      page: page ?? this.page,
      size: size ?? this.size,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BikeFilters &&
      other.type == type &&
      other.search == search &&
      other.minPrice == minPrice &&
      other.maxPrice == maxPrice &&
      other.color == color &&
      other.availableOnly == availableOnly &&
      other.page == page &&
      other.size == size;

  @override
  int get hashCode => Object.hash(
    type,
    search,
    minPrice,
    maxPrice,
    color,
    availableOnly,
    page,
    size,
  );

  Map<String, dynamic> toQuery() {
    return <String, dynamic>{
      if (type != null) 'type': type!.wire,
      if (minPrice != null) 'minPrice': minPrice,
      if (maxPrice != null) 'maxPrice': maxPrice,
      if (color != null && color!.isNotEmpty) 'color': color,
      if (availableOnly) 'status': 'AVAILABLE',
      'page': page,
      'size': size,
      'sort': 'name',
    };
  }
}
