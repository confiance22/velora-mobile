// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paged_bikes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PagedBikes {

 List<Bike> get content; int get number; int get size;@JsonKey(name: 'totalElements') int get totalElements;@JsonKey(name: 'totalPages') int get totalPages;@JsonKey(name: 'numberOfElements') int get numberOfElements; bool get first; bool get last; bool get empty;
/// Create a copy of PagedBikes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PagedBikesCopyWith<PagedBikes> get copyWith => _$PagedBikesCopyWithImpl<PagedBikes>(this as PagedBikes, _$identity);

  /// Serializes this PagedBikes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PagedBikes;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PagedBikes&&const DeepCollectionEquality().equals(other.content, _this.content)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.totalElements, _this.totalElements) || other.totalElements == _this.totalElements)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages)&&(identical(other.numberOfElements, _this.numberOfElements) || other.numberOfElements == _this.numberOfElements)&&(identical(other.first, _this.first) || other.first == _this.first)&&(identical(other.last, _this.last) || other.last == _this.last)&&(identical(other.empty, _this.empty) || other.empty == _this.empty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PagedBikes;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.content),_this.number,_this.size,_this.totalElements,_this.totalPages,_this.numberOfElements,_this.first,_this.last,_this.empty);
}

@override
String toString() {
  final _this = this as PagedBikes;
  return 'PagedBikes(content: ${_this.content}, number: ${_this.number}, size: ${_this.size}, totalElements: ${_this.totalElements}, totalPages: ${_this.totalPages}, numberOfElements: ${_this.numberOfElements}, first: ${_this.first}, last: ${_this.last}, empty: ${_this.empty})';
}


}

/// @nodoc
abstract mixin class $PagedBikesCopyWith<$Res>  {
  factory $PagedBikesCopyWith(PagedBikes value, $Res Function(PagedBikes) _then) = _$PagedBikesCopyWithImpl;
@useResult
$Res call({
 List<Bike> content, int number, int size,@JsonKey(name: 'totalElements') int totalElements,@JsonKey(name: 'totalPages') int totalPages,@JsonKey(name: 'numberOfElements') int numberOfElements, bool first, bool last, bool empty
});




}
/// @nodoc
class _$PagedBikesCopyWithImpl<$Res>
    implements $PagedBikesCopyWith<$Res> {
  _$PagedBikesCopyWithImpl(this._self, this._then);

  final PagedBikes _self;
  final $Res Function(PagedBikes) _then;

/// Create a copy of PagedBikes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? content = null,Object? number = null,Object? size = null,Object? totalElements = null,Object? totalPages = null,Object? numberOfElements = null,Object? first = null,Object? last = null,Object? empty = null,}) {
  return _then(PagedBikes(
content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as List<Bike>,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,totalElements: null == totalElements ? _self.totalElements : totalElements // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,numberOfElements: null == numberOfElements ? _self.numberOfElements : numberOfElements // ignore: cast_nullable_to_non_nullable
as int,first: null == first ? _self.first : first // ignore: cast_nullable_to_non_nullable
as bool,last: null == last ? _self.last : last // ignore: cast_nullable_to_non_nullable
as bool,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PagedBikes].
extension PagedBikesPatterns on PagedBikes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PagedBikes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PagedBikes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PagedBikes value)  $default,){
final _that = this;
switch (_that) {
case _PagedBikes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PagedBikes value)?  $default,){
final _that = this;
switch (_that) {
case _PagedBikes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Bike> content,  int number,  int size, @JsonKey(name: 'totalElements')  int totalElements, @JsonKey(name: 'totalPages')  int totalPages, @JsonKey(name: 'numberOfElements')  int numberOfElements,  bool first,  bool last,  bool empty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PagedBikes() when $default != null:
return $default(_that.content,_that.number,_that.size,_that.totalElements,_that.totalPages,_that.numberOfElements,_that.first,_that.last,_that.empty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Bike> content,  int number,  int size, @JsonKey(name: 'totalElements')  int totalElements, @JsonKey(name: 'totalPages')  int totalPages, @JsonKey(name: 'numberOfElements')  int numberOfElements,  bool first,  bool last,  bool empty)  $default,) {final _that = this;
switch (_that) {
case _PagedBikes():
return $default(_that.content,_that.number,_that.size,_that.totalElements,_that.totalPages,_that.numberOfElements,_that.first,_that.last,_that.empty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Bike> content,  int number,  int size, @JsonKey(name: 'totalElements')  int totalElements, @JsonKey(name: 'totalPages')  int totalPages, @JsonKey(name: 'numberOfElements')  int numberOfElements,  bool first,  bool last,  bool empty)?  $default,) {final _that = this;
switch (_that) {
case _PagedBikes() when $default != null:
return $default(_that.content,_that.number,_that.size,_that.totalElements,_that.totalPages,_that.numberOfElements,_that.first,_that.last,_that.empty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PagedBikes implements PagedBikes {
  const _PagedBikes({ List<Bike> content = const <Bike>[], this.number = 0, this.size = 0, @JsonKey(name: 'totalElements') this.totalElements = 0, @JsonKey(name: 'totalPages') this.totalPages = 0, @JsonKey(name: 'numberOfElements') this.numberOfElements = 0, this.first = false, this.last = false, this.empty = false}): _content = content;
  factory _PagedBikes.fromJson(Map<String, dynamic> json) => _$PagedBikesFromJson(json);

 final  List<Bike> _content;
@override@JsonKey() List<Bike> get content {
  if (_content is EqualUnmodifiableListView) return _content;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_content);
}

@override@JsonKey() final  int number;
@override@JsonKey() final  int size;
@override@JsonKey(name: 'totalElements') final  int totalElements;
@override@JsonKey(name: 'totalPages') final  int totalPages;
@override@JsonKey(name: 'numberOfElements') final  int numberOfElements;
@override@JsonKey() final  bool first;
@override@JsonKey() final  bool last;
@override@JsonKey() final  bool empty;

/// Create a copy of PagedBikes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PagedBikesCopyWith<_PagedBikes> get copyWith => __$PagedBikesCopyWithImpl<_PagedBikes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PagedBikesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PagedBikes&&const DeepCollectionEquality().equals(other.content, _content)&&(identical(other.number, number) || other.number == number)&&(identical(other.size, size) || other.size == size)&&(identical(other.totalElements, totalElements) || other.totalElements == totalElements)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages)&&(identical(other.numberOfElements, numberOfElements) || other.numberOfElements == numberOfElements)&&(identical(other.first, first) || other.first == first)&&(identical(other.last, last) || other.last == last)&&(identical(other.empty, empty) || other.empty == empty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_content),number,size,totalElements,totalPages,numberOfElements,first,last,empty);
}

@override
String toString() {
    return 'PagedBikes(content: $content, number: $number, size: $size, totalElements: $totalElements, totalPages: $totalPages, numberOfElements: $numberOfElements, first: $first, last: $last, empty: $empty)';
}


}

/// @nodoc
abstract mixin class _$PagedBikesCopyWith<$Res> implements $PagedBikesCopyWith<$Res> {
  factory _$PagedBikesCopyWith(_PagedBikes value, $Res Function(_PagedBikes) _then) = __$PagedBikesCopyWithImpl;
@override @useResult
$Res call({
 List<Bike> content, int number, int size,@JsonKey(name: 'totalElements') int totalElements,@JsonKey(name: 'totalPages') int totalPages,@JsonKey(name: 'numberOfElements') int numberOfElements, bool first, bool last, bool empty
});




}
/// @nodoc
class __$PagedBikesCopyWithImpl<$Res>
    implements _$PagedBikesCopyWith<$Res> {
  __$PagedBikesCopyWithImpl(this._self, this._then);

  final _PagedBikes _self;
  final $Res Function(_PagedBikes) _then;

/// Create a copy of PagedBikes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? content = null,Object? number = null,Object? size = null,Object? totalElements = null,Object? totalPages = null,Object? numberOfElements = null,Object? first = null,Object? last = null,Object? empty = null,}) {
  return _then(_PagedBikes(
content: null == content ? _self._content : content // ignore: cast_nullable_to_non_nullable
as List<Bike>,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,totalElements: null == totalElements ? _self.totalElements : totalElements // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,numberOfElements: null == numberOfElements ? _self.numberOfElements : numberOfElements // ignore: cast_nullable_to_non_nullable
as int,first: null == first ? _self.first : first // ignore: cast_nullable_to_non_nullable
as bool,last: null == last ? _self.last : last // ignore: cast_nullable_to_non_nullable
as bool,empty: null == empty ? _self.empty : empty // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
