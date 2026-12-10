// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nearby_driver.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NearbyDriver {

 String get id;@RideCategoryConverter() RideCategory get category; LatLng get location;
/// Create a copy of NearbyDriver
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyDriverCopyWith<NearbyDriver> get copyWith => _$NearbyDriverCopyWithImpl<NearbyDriver>(this as NearbyDriver, _$identity);

  /// Serializes this NearbyDriver to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NearbyDriver;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyDriver&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.location, _this.location) || other.location == _this.location));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NearbyDriver;
  return Object.hash(runtimeType,_this.id,_this.category,_this.location);
}

@override
String toString() {
  final _this = this as NearbyDriver;
  return 'NearbyDriver(id: ${_this.id}, category: ${_this.category}, location: ${_this.location})';
}


}

/// @nodoc
abstract mixin class $NearbyDriverCopyWith<$Res>  {
  factory $NearbyDriverCopyWith(NearbyDriver value, $Res Function(NearbyDriver) _then) = _$NearbyDriverCopyWithImpl;
@useResult
$Res call({
 String id,@RideCategoryConverter() RideCategory category, LatLng location
});


$LatLngCopyWith<$Res> get location;

}
/// @nodoc
class _$NearbyDriverCopyWithImpl<$Res>
    implements $NearbyDriverCopyWith<$Res> {
  _$NearbyDriverCopyWithImpl(this._self, this._then);

  final NearbyDriver _self;
  final $Res Function(NearbyDriver) _then;

/// Create a copy of NearbyDriver
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? location = null,}) {
  return _then(NearbyDriver(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as RideCategory,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as LatLng,
  ));
}
/// Create a copy of NearbyDriver
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LatLngCopyWith<$Res> get location {
  
  return $LatLngCopyWith<$Res>(_self.location, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// Adds pattern-matching-related methods to [NearbyDriver].
extension NearbyDriverPatterns on NearbyDriver {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NearbyDriver value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NearbyDriver() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NearbyDriver value)  $default,){
final _that = this;
switch (_that) {
case _NearbyDriver():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NearbyDriver value)?  $default,){
final _that = this;
switch (_that) {
case _NearbyDriver() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @RideCategoryConverter()  RideCategory category,  LatLng location)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NearbyDriver() when $default != null:
return $default(_that.id,_that.category,_that.location);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @RideCategoryConverter()  RideCategory category,  LatLng location)  $default,) {final _that = this;
switch (_that) {
case _NearbyDriver():
return $default(_that.id,_that.category,_that.location);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @RideCategoryConverter()  RideCategory category,  LatLng location)?  $default,) {final _that = this;
switch (_that) {
case _NearbyDriver() when $default != null:
return $default(_that.id,_that.category,_that.location);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NearbyDriver implements NearbyDriver {
  const _NearbyDriver({required this.id, @RideCategoryConverter() required this.category, required this.location});
  factory _NearbyDriver.fromJson(Map<String, dynamic> json) => _$NearbyDriverFromJson(json);

@override final  String id;
@override@RideCategoryConverter() final  RideCategory category;
@override final  LatLng location;

/// Create a copy of NearbyDriver
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NearbyDriverCopyWith<_NearbyDriver> get copyWith => __$NearbyDriverCopyWithImpl<_NearbyDriver>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NearbyDriverToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NearbyDriver&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.location, location) || other.location == location));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,category,location);
}

@override
String toString() {
    return 'NearbyDriver(id: $id, category: $category, location: $location)';
}


}

/// @nodoc
abstract mixin class _$NearbyDriverCopyWith<$Res> implements $NearbyDriverCopyWith<$Res> {
  factory _$NearbyDriverCopyWith(_NearbyDriver value, $Res Function(_NearbyDriver) _then) = __$NearbyDriverCopyWithImpl;
@override @useResult
$Res call({
 String id,@RideCategoryConverter() RideCategory category, LatLng location
});


@override $LatLngCopyWith<$Res> get location;

}
/// @nodoc
class __$NearbyDriverCopyWithImpl<$Res>
    implements _$NearbyDriverCopyWith<$Res> {
  __$NearbyDriverCopyWithImpl(this._self, this._then);

  final _NearbyDriver _self;
  final $Res Function(_NearbyDriver) _then;

/// Create a copy of NearbyDriver
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? location = null,}) {
  return _then(_NearbyDriver(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as RideCategory,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as LatLng,
  ));
}

/// Create a copy of NearbyDriver
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LatLngCopyWith<$Res> get location {
  
  return $LatLngCopyWith<$Res>(_self.location, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}

// dart format on
