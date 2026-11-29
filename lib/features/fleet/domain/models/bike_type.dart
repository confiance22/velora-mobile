enum BikeType {
  city,
  mountain,
  electric;

  String get wire => name.toUpperCase();

  String get label => switch (this) {
    BikeType.city => 'City',
    BikeType.mountain => 'Mountain',
    BikeType.electric => 'Electric',
  };

  static BikeType fromWire(String? value) {
    return switch (value?.toUpperCase()) {
      'MOUNTAIN' => BikeType.mountain,
      'ELECTRIC' => BikeType.electric,
      _ => BikeType.city,
    };
  }
}
