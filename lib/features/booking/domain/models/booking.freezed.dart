// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Booking {

 int get id;@JsonKey(name: 'bikeId') int get bikeId; Bike? get bike; User? get user;@JsonKey(name: 'startTime') DateTime get startTime;@JsonKey(name: 'endTime') DateTime get endTime;@JsonKey(name: 'totalPrice') double get totalPrice;@JsonKey(defaultValue: 'PENDING') String get status;@JsonKey(name: 'createdAt') DateTime? get createdAt;
/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingCopyWith<Booking> get copyWith => _$BookingCopyWithImpl<Booking>(this as Booking, _$identity);

  /// Serializes this Booking to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Booking;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Booking&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.bikeId, _this.bikeId) || other.bikeId == _this.bikeId)&&(identical(other.bike, _this.bike) || other.bike == _this.bike)&&(identical(other.user, _this.user) || other.user == _this.user)&&(identical(other.startTime, _this.startTime) || other.startTime == _this.startTime)&&(identical(other.endTime, _this.endTime) || other.endTime == _this.endTime)&&(identical(other.totalPrice, _this.totalPrice) || other.totalPrice == _this.totalPrice)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Booking;
  return Object.hash(runtimeType,_this.id,_this.bikeId,_this.bike,_this.user,_this.startTime,_this.endTime,_this.totalPrice,_this.status,_this.createdAt);
}

@override
String toString() {
  final _this = this as Booking;
  return 'Booking(id: ${_this.id}, bikeId: ${_this.bikeId}, bike: ${_this.bike}, user: ${_this.user}, startTime: ${_this.startTime}, endTime: ${_this.endTime}, totalPrice: ${_this.totalPrice}, status: ${_this.status}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $BookingCopyWith<$Res>  {
  factory $BookingCopyWith(Booking value, $Res Function(Booking) _then) = _$BookingCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'bikeId') int bikeId, Bike? bike, User? user,@JsonKey(name: 'startTime') DateTime startTime,@JsonKey(name: 'endTime') DateTime endTime,@JsonKey(name: 'totalPrice') double totalPrice,@JsonKey(defaultValue: 'PENDING') String status,@JsonKey(name: 'createdAt') DateTime? createdAt
});


$BikeCopyWith<$Res>? get bike;$UserCopyWith<$Res>? get user;

}
/// @nodoc
class _$BookingCopyWithImpl<$Res>
    implements $BookingCopyWith<$Res> {
  _$BookingCopyWithImpl(this._self, this._then);

  final Booking _self;
  final $Res Function(Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? bikeId = null,Object? bike = freezed,Object? user = freezed,Object? startTime = null,Object? endTime = null,Object? totalPrice = null,Object? status = null,Object? createdAt = freezed,}) {
  return _then(Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,bikeId: null == bikeId ? _self.bikeId : bikeId // ignore: cast_nullable_to_non_nullable
as int,bike: freezed == bike ? _self.bike : bike // ignore: cast_nullable_to_non_nullable
as Bike?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User?,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BikeCopyWith<$Res>? get bike {
    if (_self.bike == null) {
    return null;
  }

  return $BikeCopyWith<$Res>(_self.bike!, (value) {
    return _then(_self.copyWith(bike: value));
  });
}/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $UserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [Booking].
extension BookingPatterns on Booking {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Booking value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Booking value)  $default,){
final _that = this;
switch (_that) {
case _Booking():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Booking value)?  $default,){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'bikeId')  int bikeId,  Bike? bike,  User? user, @JsonKey(name: 'startTime')  DateTime startTime, @JsonKey(name: 'endTime')  DateTime endTime, @JsonKey(name: 'totalPrice')  double totalPrice, @JsonKey(defaultValue: 'PENDING')  String status, @JsonKey(name: 'createdAt')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.bikeId,_that.bike,_that.user,_that.startTime,_that.endTime,_that.totalPrice,_that.status,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'bikeId')  int bikeId,  Bike? bike,  User? user, @JsonKey(name: 'startTime')  DateTime startTime, @JsonKey(name: 'endTime')  DateTime endTime, @JsonKey(name: 'totalPrice')  double totalPrice, @JsonKey(defaultValue: 'PENDING')  String status, @JsonKey(name: 'createdAt')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _Booking():
return $default(_that.id,_that.bikeId,_that.bike,_that.user,_that.startTime,_that.endTime,_that.totalPrice,_that.status,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'bikeId')  int bikeId,  Bike? bike,  User? user, @JsonKey(name: 'startTime')  DateTime startTime, @JsonKey(name: 'endTime')  DateTime endTime, @JsonKey(name: 'totalPrice')  double totalPrice, @JsonKey(defaultValue: 'PENDING')  String status, @JsonKey(name: 'createdAt')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.bikeId,_that.bike,_that.user,_that.startTime,_that.endTime,_that.totalPrice,_that.status,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Booking implements Booking {
  const _Booking({required this.id, @JsonKey(name: 'bikeId') required this.bikeId, this.bike, this.user, @JsonKey(name: 'startTime') required this.startTime, @JsonKey(name: 'endTime') required this.endTime, @JsonKey(name: 'totalPrice') required this.totalPrice, @JsonKey(defaultValue: 'PENDING') this.status = 'PENDING', @JsonKey(name: 'createdAt') this.createdAt});
  factory _Booking.fromJson(Map<String, dynamic> json) => _$BookingFromJson(json);

@override final  int id;
@override@JsonKey(name: 'bikeId') final  int bikeId;
@override final  Bike? bike;
@override final  User? user;
@override@JsonKey(name: 'startTime') final  DateTime startTime;
@override@JsonKey(name: 'endTime') final  DateTime endTime;
@override@JsonKey(name: 'totalPrice') final  double totalPrice;
@override@JsonKey(defaultValue: 'PENDING') final  String status;
@override@JsonKey(name: 'createdAt') final  DateTime? createdAt;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingCopyWith<_Booking> get copyWith => __$BookingCopyWithImpl<_Booking>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Booking&&(identical(other.id, id) || other.id == id)&&(identical(other.bikeId, bikeId) || other.bikeId == bikeId)&&(identical(other.bike, bike) || other.bike == bike)&&(identical(other.user, user) || other.user == user)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.totalPrice, totalPrice) || other.totalPrice == totalPrice)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,bikeId,bike,user,startTime,endTime,totalPrice,status,createdAt);
}

@override
String toString() {
    return 'Booking(id: $id, bikeId: $bikeId, bike: $bike, user: $user, startTime: $startTime, endTime: $endTime, totalPrice: $totalPrice, status: $status, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$BookingCopyWith<$Res> implements $BookingCopyWith<$Res> {
  factory _$BookingCopyWith(_Booking value, $Res Function(_Booking) _then) = __$BookingCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'bikeId') int bikeId, Bike? bike, User? user,@JsonKey(name: 'startTime') DateTime startTime,@JsonKey(name: 'endTime') DateTime endTime,@JsonKey(name: 'totalPrice') double totalPrice,@JsonKey(defaultValue: 'PENDING') String status,@JsonKey(name: 'createdAt') DateTime? createdAt
});


@override $BikeCopyWith<$Res>? get bike;@override $UserCopyWith<$Res>? get user;

}
/// @nodoc
class __$BookingCopyWithImpl<$Res>
    implements _$BookingCopyWith<$Res> {
  __$BookingCopyWithImpl(this._self, this._then);

  final _Booking _self;
  final $Res Function(_Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? bikeId = null,Object? bike = freezed,Object? user = freezed,Object? startTime = null,Object? endTime = null,Object? totalPrice = null,Object? status = null,Object? createdAt = freezed,}) {
  return _then(_Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,bikeId: null == bikeId ? _self.bikeId : bikeId // ignore: cast_nullable_to_non_nullable
as int,bike: freezed == bike ? _self.bike : bike // ignore: cast_nullable_to_non_nullable
as Bike?,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as User?,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: null == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as double,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BikeCopyWith<$Res>? get bike {
    if (_self.bike == null) {
    return null;
  }

  return $BikeCopyWith<$Res>(_self.bike!, (value) {
    return _then(_self.copyWith(bike: value));
  });
}/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $UserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on
