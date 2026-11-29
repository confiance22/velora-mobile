import 'package:freezed_annotation/freezed_annotation.dart';

import 'bike_type.dart';

part 'bike.freezed.dart';
part 'bike.g.dart';

@freezed
abstract class Bike with _$Bike {
  const factory Bike({
    required int id,
    required String name,
    required String type,
    String? description,
    @JsonKey(name: 'pricePerHour') required double pricePerHour,
    @JsonKey(name: 'pricePerDay') required double pricePerDay,
    @JsonKey(name: 'colorOptions')
    @Default(<String>[])
    List<String> colorOptions,
    @JsonKey(name: 'modelUrl') String? modelUrl,
    @JsonKey(name: 'imageUrl') String? imageUrl,
    @JsonKey(defaultValue: 'AVAILABLE') @Default('AVAILABLE') String status,
    @JsonKey(name: 'specs')
    @Default(<String, String>{})
    Map<String, String> specs,
  }) = _Bike;

  factory Bike.fromJson(Map<String, dynamic> json) => _$BikeFromJson(json);
}

extension BikeX on Bike {
  BikeType get bikeType => BikeType.fromWire(type);

  bool get isAvailable => status.toUpperCase() == 'AVAILABLE';

  String get modelAsset {
    final value = modelUrl?.trim();
    if (value == null || value.isEmpty) return 'assets/models/city.glb';
    final name = value.split(RegExp(r'[\\/]')).last;
    if (!name.toLowerCase().endsWith('.glb')) return 'assets/models/city.glb';
    final lower = name.toLowerCase();
    if (lower.contains('mountain')) return 'assets/models/mountain.glb';
    if (lower.contains('electric')) return 'assets/models/electric.glb';
    return 'assets/models/city.glb';
  }

  List<String> get palette {
    if (colorOptions.isNotEmpty) return colorOptions;
    return const <String>['#C6FF00', '#00E5FF', '#7C3AED', '#FF5A1F'];
  }
}
