import 'package:freezed_annotation/freezed_annotation.dart';

import 'bike.dart';

part 'paged_bikes.freezed.dart';
part 'paged_bikes.g.dart';

@freezed
abstract class PagedBikes with _$PagedBikes {
  const factory PagedBikes({
    @Default(<Bike>[]) List<Bike> content,
    @Default(0) int number,
    @Default(0) int size,
    @JsonKey(name: 'totalElements') @Default(0) int totalElements,
    @JsonKey(name: 'totalPages') @Default(0) int totalPages,
    @JsonKey(name: 'numberOfElements') @Default(0) int numberOfElements,
    @Default(false) bool first,
    @Default(false) bool last,
    @Default(false) bool empty,
  }) = _PagedBikes;

  factory PagedBikes.fromJson(Map<String, dynamic> json) =>
      _$PagedBikesFromJson(json);
}
