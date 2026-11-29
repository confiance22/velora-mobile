// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bike.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Bike {

 int get id; String get name; String get type; String? get description;@JsonKey(name: 'pricePerHour') double get pricePerHour;@JsonKey(name: 'pricePerDay') double get pricePerDay;@JsonKey(name: 'colorOptions') List<String> get colorOptions;@JsonKey(name: 'modelUrl') String? get modelUrl;@JsonKey(name: 'imageUrl') String? get imageUrl;@JsonKey(defaultValue: 'AVAILABLE') String get status;@JsonKey(name: 'specs') Map<String, String> get specs;
/// Create a copy of Bike
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BikeCopyWith<Bike> get copyWith => _$BikeCopyWithImpl<Bike>(this as Bike, _$identity);

  /// Serializes this Bike to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Bike;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Bike&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.pricePerHour, _this.pricePerHour) || other.pricePerHour == _this.pricePerHour)&&(identical(other.pricePerDay, _this.pricePerDay) || other.pricePerDay == _this.pricePerDay)&&const DeepCollectionEquality().equals(other.colorOptions, _this.colorOptions)&&(identical(other.modelUrl, _this.modelUrl) || other.modelUrl == _this.modelUrl)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.specs, _this.specs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Bike;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,_this.description,_this.pricePerHour,_this.pricePerDay,const DeepCollectionEquality().hash(_this.colorOptions),_this.modelUrl,_this.imageUrl,_this.status,const DeepCollectionEquality().hash(_this.specs));
}

@override
String toString() {
  final _this = this as Bike;
  return 'Bike(id: ${_this.id}, name: ${_this.name}, type: ${_this.type}, description: ${_this.description}, pricePerHour: ${_this.pricePerHour}, pricePerDay: ${_this.pricePerDay}, colorOptions: ${_this.colorOptions}, modelUrl: ${_this.modelUrl}, imageUrl: ${_this.imageUrl}, status: ${_this.status}, specs: ${_this.specs})';
}


}

/// @nodoc
abstract mixin class $BikeCopyWith<$Res>  {
  factory $BikeCopyWith(Bike value, $Res Function(Bike) _then) = _$BikeCopyWithImpl;
@useResult
$Res call({
 int id, String name, String type, String? description,@JsonKey(name: 'pricePerHour') double pricePerHour,@JsonKey(name: 'pricePerDay') double pricePerDay,@JsonKey(name: 'colorOptions') List<String> colorOptions,@JsonKey(name: 'modelUrl') String? modelUrl,@JsonKey(name: 'imageUrl') String? imageUrl,@JsonKey(defaultValue: 'AVAILABLE') String status,@JsonKey(name: 'specs') Map<String, String> specs
});




}
/// @nodoc
class _$BikeCopyWithImpl<$Res>
    implements $BikeCopyWith<$Res> {
  _$BikeCopyWithImpl(this._self, this._then);

  final Bike _self;
  final $Res Function(Bike) _then;

/// Create a copy of Bike
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? description = freezed,Object? pricePerHour = null,Object? pricePerDay = null,Object? colorOptions = null,Object? modelUrl = freezed,Object? imageUrl = freezed,Object? status = null,Object? specs = null,}) {
  return _then(Bike(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,pricePerHour: null == pricePerHour ? _self.pricePerHour : pricePerHour // ignore: cast_nullable_to_non_nullable
as double,pricePerDay: null == pricePerDay ? _self.pricePerDay : pricePerDay // ignore: cast_nullable_to_non_nullable
as double,colorOptions: null == colorOptions ? _self.colorOptions : colorOptions // ignore: cast_nullable_to_non_nullable
as List<String>,modelUrl: freezed == modelUrl ? _self.modelUrl : modelUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,specs: null == specs ? _self.specs : specs // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Bike].
extension BikePatterns on Bike {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Bike value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Bike() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Bike value)  $default,){
final _that = this;
switch (_that) {
case _Bike():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Bike value)?  $default,){
final _that = this;
switch (_that) {
case _Bike() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String type,  String? description, @JsonKey(name: 'pricePerHour')  double pricePerHour, @JsonKey(name: 'pricePerDay')  double pricePerDay, @JsonKey(name: 'colorOptions')  List<String> colorOptions, @JsonKey(name: 'modelUrl')  String? modelUrl, @JsonKey(name: 'imageUrl')  String? imageUrl, @JsonKey(defaultValue: 'AVAILABLE')  String status, @JsonKey(name: 'specs')  Map<String, String> specs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Bike() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.description,_that.pricePerHour,_that.pricePerDay,_that.colorOptions,_that.modelUrl,_that.imageUrl,_that.status,_that.specs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String type,  String? description, @JsonKey(name: 'pricePerHour')  double pricePerHour, @JsonKey(name: 'pricePerDay')  double pricePerDay, @JsonKey(name: 'colorOptions')  List<String> colorOptions, @JsonKey(name: 'modelUrl')  String? modelUrl, @JsonKey(name: 'imageUrl')  String? imageUrl, @JsonKey(defaultValue: 'AVAILABLE')  String status, @JsonKey(name: 'specs')  Map<String, String> specs)  $default,) {final _that = this;
switch (_that) {
case _Bike():
return $default(_that.id,_that.name,_that.type,_that.description,_that.pricePerHour,_that.pricePerDay,_that.colorOptions,_that.modelUrl,_that.imageUrl,_that.status,_that.specs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String type,  String? description, @JsonKey(name: 'pricePerHour')  double pricePerHour, @JsonKey(name: 'pricePerDay')  double pricePerDay, @JsonKey(name: 'colorOptions')  List<String> colorOptions, @JsonKey(name: 'modelUrl')  String? modelUrl, @JsonKey(name: 'imageUrl')  String? imageUrl, @JsonKey(defaultValue: 'AVAILABLE')  String status, @JsonKey(name: 'specs')  Map<String, String> specs)?  $default,) {final _that = this;
switch (_that) {
case _Bike() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.description,_that.pricePerHour,_that.pricePerDay,_that.colorOptions,_that.modelUrl,_that.imageUrl,_that.status,_that.specs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Bike implements Bike {
  const _Bike({required this.id, required this.name, required this.type, this.description, @JsonKey(name: 'pricePerHour') required this.pricePerHour, @JsonKey(name: 'pricePerDay') required this.pricePerDay, @JsonKey(name: 'colorOptions')  List<String> colorOptions = const <String>[], @JsonKey(name: 'modelUrl') this.modelUrl, @JsonKey(name: 'imageUrl') this.imageUrl, @JsonKey(defaultValue: 'AVAILABLE') this.status = 'AVAILABLE', @JsonKey(name: 'specs')  Map<String, String> specs = const <String, String>{}}): _colorOptions = colorOptions,_specs = specs;
  factory _Bike.fromJson(Map<String, dynamic> json) => _$BikeFromJson(json);

@override final  int id;
@override final  String name;
@override final  String type;
@override final  String? description;
@override@JsonKey(name: 'pricePerHour') final  double pricePerHour;
@override@JsonKey(name: 'pricePerDay') final  double pricePerDay;
 final  List<String> _colorOptions;
@override@JsonKey(name: 'colorOptions') List<String> get colorOptions {
  if (_colorOptions is EqualUnmodifiableListView) return _colorOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colorOptions);
}

@override@JsonKey(name: 'modelUrl') final  String? modelUrl;
@override@JsonKey(name: 'imageUrl') final  String? imageUrl;
@override@JsonKey(defaultValue: 'AVAILABLE') final  String status;
 final  Map<String, String> _specs;
@override@JsonKey(name: 'specs') Map<String, String> get specs {
  if (_specs is EqualUnmodifiableMapView) return _specs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_specs);
}


/// Create a copy of Bike
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BikeCopyWith<_Bike> get copyWith => __$BikeCopyWithImpl<_Bike>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BikeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Bike&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.description, description) || other.description == description)&&(identical(other.pricePerHour, pricePerHour) || other.pricePerHour == pricePerHour)&&(identical(other.pricePerDay, pricePerDay) || other.pricePerDay == pricePerDay)&&const DeepCollectionEquality().equals(other.colorOptions, _colorOptions)&&(identical(other.modelUrl, modelUrl) || other.modelUrl == modelUrl)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.specs, _specs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type,description,pricePerHour,pricePerDay,const DeepCollectionEquality().hash(_colorOptions),modelUrl,imageUrl,status,const DeepCollectionEquality().hash(_specs));
}

@override
String toString() {
    return 'Bike(id: $id, name: $name, type: $type, description: $description, pricePerHour: $pricePerHour, pricePerDay: $pricePerDay, colorOptions: $colorOptions, modelUrl: $modelUrl, imageUrl: $imageUrl, status: $status, specs: $specs)';
}


}

/// @nodoc
abstract mixin class _$BikeCopyWith<$Res> implements $BikeCopyWith<$Res> {
  factory _$BikeCopyWith(_Bike value, $Res Function(_Bike) _then) = __$BikeCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String type, String? description,@JsonKey(name: 'pricePerHour') double pricePerHour,@JsonKey(name: 'pricePerDay') double pricePerDay,@JsonKey(name: 'colorOptions') List<String> colorOptions,@JsonKey(name: 'modelUrl') String? modelUrl,@JsonKey(name: 'imageUrl') String? imageUrl,@JsonKey(defaultValue: 'AVAILABLE') String status,@JsonKey(name: 'specs') Map<String, String> specs
});




}
/// @nodoc
class __$BikeCopyWithImpl<$Res>
    implements _$BikeCopyWith<$Res> {
  __$BikeCopyWithImpl(this._self, this._then);

  final _Bike _self;
  final $Res Function(_Bike) _then;

/// Create a copy of Bike
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? description = freezed,Object? pricePerHour = null,Object? pricePerDay = null,Object? colorOptions = null,Object? modelUrl = freezed,Object? imageUrl = freezed,Object? status = null,Object? specs = null,}) {
  return _then(_Bike(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,pricePerHour: null == pricePerHour ? _self.pricePerHour : pricePerHour // ignore: cast_nullable_to_non_nullable
as double,pricePerDay: null == pricePerDay ? _self.pricePerDay : pricePerDay // ignore: cast_nullable_to_non_nullable
as double,colorOptions: null == colorOptions ? _self._colorOptions : colorOptions // ignore: cast_nullable_to_non_nullable
as List<String>,modelUrl: freezed == modelUrl ? _self.modelUrl : modelUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,specs: null == specs ? _self._specs : specs // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

// dart format on
