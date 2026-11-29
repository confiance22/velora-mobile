// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'availability.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BusyInterval {

 DateTime get start; DateTime get end; String get status;
/// Create a copy of BusyInterval
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusyIntervalCopyWith<BusyInterval> get copyWith => _$BusyIntervalCopyWithImpl<BusyInterval>(this as BusyInterval, _$identity);

  /// Serializes this BusyInterval to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BusyInterval;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusyInterval&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.status, _this.status) || other.status == _this.status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BusyInterval;
  return Object.hash(runtimeType,_this.start,_this.end,_this.status);
}

@override
String toString() {
  final _this = this as BusyInterval;
  return 'BusyInterval(start: ${_this.start}, end: ${_this.end}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $BusyIntervalCopyWith<$Res>  {
  factory $BusyIntervalCopyWith(BusyInterval value, $Res Function(BusyInterval) _then) = _$BusyIntervalCopyWithImpl;
@useResult
$Res call({
 DateTime start, DateTime end, String status
});




}
/// @nodoc
class _$BusyIntervalCopyWithImpl<$Res>
    implements $BusyIntervalCopyWith<$Res> {
  _$BusyIntervalCopyWithImpl(this._self, this._then);

  final BusyInterval _self;
  final $Res Function(BusyInterval) _then;

/// Create a copy of BusyInterval
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,Object? status = null,}) {
  return _then(BusyInterval(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BusyInterval].
extension BusyIntervalPatterns on BusyInterval {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusyInterval value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusyInterval() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusyInterval value)  $default,){
final _that = this;
switch (_that) {
case _BusyInterval():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusyInterval value)?  $default,){
final _that = this;
switch (_that) {
case _BusyInterval() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  String status)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusyInterval() when $default != null:
return $default(_that.start,_that.end,_that.status);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime start,  DateTime end,  String status)  $default,) {final _that = this;
switch (_that) {
case _BusyInterval():
return $default(_that.start,_that.end,_that.status);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime start,  DateTime end,  String status)?  $default,) {final _that = this;
switch (_that) {
case _BusyInterval() when $default != null:
return $default(_that.start,_that.end,_that.status);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BusyInterval implements BusyInterval {
  const _BusyInterval({required this.start, required this.end, required this.status});
  factory _BusyInterval.fromJson(Map<String, dynamic> json) => _$BusyIntervalFromJson(json);

@override final  DateTime start;
@override final  DateTime end;
@override final  String status;

/// Create a copy of BusyInterval
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusyIntervalCopyWith<_BusyInterval> get copyWith => __$BusyIntervalCopyWithImpl<_BusyInterval>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BusyIntervalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusyInterval&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.status, status) || other.status == status));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,start,end,status);
}

@override
String toString() {
    return 'BusyInterval(start: $start, end: $end, status: $status)';
}


}

/// @nodoc
abstract mixin class _$BusyIntervalCopyWith<$Res> implements $BusyIntervalCopyWith<$Res> {
  factory _$BusyIntervalCopyWith(_BusyInterval value, $Res Function(_BusyInterval) _then) = __$BusyIntervalCopyWithImpl;
@override @useResult
$Res call({
 DateTime start, DateTime end, String status
});




}
/// @nodoc
class __$BusyIntervalCopyWithImpl<$Res>
    implements _$BusyIntervalCopyWith<$Res> {
  __$BusyIntervalCopyWithImpl(this._self, this._then);

  final _BusyInterval _self;
  final $Res Function(_BusyInterval) _then;

/// Create a copy of BusyInterval
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,Object? status = null,}) {
  return _then(_BusyInterval(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Availability {

@JsonKey(name: 'bikeId') int get bikeId; DateTime get from; DateTime get to; bool get available; List<BusyInterval> get conflicts;
/// Create a copy of Availability
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AvailabilityCopyWith<Availability> get copyWith => _$AvailabilityCopyWithImpl<Availability>(this as Availability, _$identity);

  /// Serializes this Availability to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Availability;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Availability&&(identical(other.bikeId, _this.bikeId) || other.bikeId == _this.bikeId)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.available, _this.available) || other.available == _this.available)&&const DeepCollectionEquality().equals(other.conflicts, _this.conflicts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Availability;
  return Object.hash(runtimeType,_this.bikeId,_this.from,_this.to,_this.available,const DeepCollectionEquality().hash(_this.conflicts));
}

@override
String toString() {
  final _this = this as Availability;
  return 'Availability(bikeId: ${_this.bikeId}, from: ${_this.from}, to: ${_this.to}, available: ${_this.available}, conflicts: ${_this.conflicts})';
}


}

/// @nodoc
abstract mixin class $AvailabilityCopyWith<$Res>  {
  factory $AvailabilityCopyWith(Availability value, $Res Function(Availability) _then) = _$AvailabilityCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'bikeId') int bikeId, DateTime from, DateTime to, bool available, List<BusyInterval> conflicts
});




}
/// @nodoc
class _$AvailabilityCopyWithImpl<$Res>
    implements $AvailabilityCopyWith<$Res> {
  _$AvailabilityCopyWithImpl(this._self, this._then);

  final Availability _self;
  final $Res Function(Availability) _then;

/// Create a copy of Availability
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bikeId = null,Object? from = null,Object? to = null,Object? available = null,Object? conflicts = null,}) {
  return _then(Availability(
bikeId: null == bikeId ? _self.bikeId : bikeId // ignore: cast_nullable_to_non_nullable
as int,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,conflicts: null == conflicts ? _self.conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<BusyInterval>,
  ));
}

}


/// Adds pattern-matching-related methods to [Availability].
extension AvailabilityPatterns on Availability {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Availability value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Availability() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Availability value)  $default,){
final _that = this;
switch (_that) {
case _Availability():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Availability value)?  $default,){
final _that = this;
switch (_that) {
case _Availability() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'bikeId')  int bikeId,  DateTime from,  DateTime to,  bool available,  List<BusyInterval> conflicts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Availability() when $default != null:
return $default(_that.bikeId,_that.from,_that.to,_that.available,_that.conflicts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'bikeId')  int bikeId,  DateTime from,  DateTime to,  bool available,  List<BusyInterval> conflicts)  $default,) {final _that = this;
switch (_that) {
case _Availability():
return $default(_that.bikeId,_that.from,_that.to,_that.available,_that.conflicts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'bikeId')  int bikeId,  DateTime from,  DateTime to,  bool available,  List<BusyInterval> conflicts)?  $default,) {final _that = this;
switch (_that) {
case _Availability() when $default != null:
return $default(_that.bikeId,_that.from,_that.to,_that.available,_that.conflicts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Availability implements Availability {
  const _Availability({@JsonKey(name: 'bikeId') required this.bikeId, required this.from, required this.to, this.available = false,  List<BusyInterval> conflicts = const <BusyInterval>[]}): _conflicts = conflicts;
  factory _Availability.fromJson(Map<String, dynamic> json) => _$AvailabilityFromJson(json);

@override@JsonKey(name: 'bikeId') final  int bikeId;
@override final  DateTime from;
@override final  DateTime to;
@override@JsonKey() final  bool available;
 final  List<BusyInterval> _conflicts;
@override@JsonKey() List<BusyInterval> get conflicts {
  if (_conflicts is EqualUnmodifiableListView) return _conflicts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conflicts);
}


/// Create a copy of Availability
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AvailabilityCopyWith<_Availability> get copyWith => __$AvailabilityCopyWithImpl<_Availability>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AvailabilityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Availability&&(identical(other.bikeId, bikeId) || other.bikeId == bikeId)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.available, available) || other.available == available)&&const DeepCollectionEquality().equals(other.conflicts, _conflicts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,bikeId,from,to,available,const DeepCollectionEquality().hash(_conflicts));
}

@override
String toString() {
    return 'Availability(bikeId: $bikeId, from: $from, to: $to, available: $available, conflicts: $conflicts)';
}


}

/// @nodoc
abstract mixin class _$AvailabilityCopyWith<$Res> implements $AvailabilityCopyWith<$Res> {
  factory _$AvailabilityCopyWith(_Availability value, $Res Function(_Availability) _then) = __$AvailabilityCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'bikeId') int bikeId, DateTime from, DateTime to, bool available, List<BusyInterval> conflicts
});




}
/// @nodoc
class __$AvailabilityCopyWithImpl<$Res>
    implements _$AvailabilityCopyWith<$Res> {
  __$AvailabilityCopyWithImpl(this._self, this._then);

  final _Availability _self;
  final $Res Function(_Availability) _then;

/// Create a copy of Availability
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bikeId = null,Object? from = null,Object? to = null,Object? available = null,Object? conflicts = null,}) {
  return _then(_Availability(
bikeId: null == bikeId ? _self.bikeId : bikeId // ignore: cast_nullable_to_non_nullable
as int,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as DateTime,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as DateTime,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,conflicts: null == conflicts ? _self._conflicts : conflicts // ignore: cast_nullable_to_non_nullable
as List<BusyInterval>,
  ));
}


}

// dart format on
