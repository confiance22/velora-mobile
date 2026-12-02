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

  /// The live detail viewer always uses the single bundled VELORA model.
  /// `modelUrl` remains part of the API payload but no longer selects a
  /// network-fetched asset.
  String get modelAsset => 'assets/models/velora.glb';

  List<String> get palette {
    if (colorOptions.isNotEmpty) return colorOptions;
    return const <String>[
      '#5CC8FF',
      '#F3F9FF',
      '#2CA9F0',
      '#0C86CC',
      '#05080B',
    ];
  }
}
