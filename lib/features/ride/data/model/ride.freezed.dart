// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ride.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Ride {

 String get id;@RideStatusConverter() RideStatus get status;@RideCategoryConverter() RideCategory get category; Place get pickup; Place get destination;/// The price shown when booking.
 FareEstimate get estimate; DateTime get createdAt; Driver? get driver;/// Minutes until the driver reaches the pickup (while arriving).
 int? get driverEtaMinutes;/// Set when the ride is completed.
 int? get finalFare;
/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RideCopyWith<Ride> get copyWith => _$RideCopyWithImpl<Ride>(this as Ride, _$identity);

  /// Serializes this Ride to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Ride;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ride&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.pickup, _this.pickup) || other.pickup == _this.pickup)&&(identical(other.destination, _this.destination) || other.destination == _this.destination)&&(identical(other.estimate, _this.estimate) || other.estimate == _this.estimate)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.driver, _this.driver) || other.driver == _this.driver)&&(identical(other.driverEtaMinutes, _this.driverEtaMinutes) || other.driverEtaMinutes == _this.driverEtaMinutes)&&(identical(other.finalFare, _this.finalFare) || other.finalFare == _this.finalFare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Ride;
  return Object.hash(runtimeType,_this.id,_this.status,_this.category,_this.pickup,_this.destination,_this.estimate,_this.createdAt,_this.driver,_this.driverEtaMinutes,_this.finalFare);
}

@override
String toString() {
  final _this = this as Ride;
  return 'Ride(id: ${_this.id}, status: ${_this.status}, category: ${_this.category}, pickup: ${_this.pickup}, destination: ${_this.destination}, estimate: ${_this.estimate}, createdAt: ${_this.createdAt}, driver: ${_this.driver}, driverEtaMinutes: ${_this.driverEtaMinutes}, finalFare: ${_this.finalFare})';
}


}

/// @nodoc
abstract mixin class $RideCopyWith<$Res>  {
  factory $RideCopyWith(Ride value, $Res Function(Ride) _then) = _$RideCopyWithImpl;
@useResult
$Res call({
 String id,@RideStatusConverter() RideStatus status,@RideCategoryConverter() RideCategory category, Place pickup, Place destination, FareEstimate estimate, DateTime createdAt, Driver? driver, int? driverEtaMinutes, int? finalFare
});


$PlaceCopyWith<$Res> get pickup;$PlaceCopyWith<$Res> get destination;$FareEstimateCopyWith<$Res> get estimate;$DriverCopyWith<$Res>? get driver;

}
/// @nodoc
class _$RideCopyWithImpl<$Res>
    implements $RideCopyWith<$Res> {
  _$RideCopyWithImpl(this._self, this._then);

  final Ride _self;
  final $Res Function(Ride) _then;

/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? category = null,Object? pickup = null,Object? destination = null,Object? estimate = null,Object? createdAt = null,Object? driver = freezed,Object? driverEtaMinutes = freezed,Object? finalFare = freezed,}) {
  return _then(Ride(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RideStatus,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as RideCategory,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as Place,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as Place,estimate: null == estimate ? _self.estimate : estimate // ignore: cast_nullable_to_non_nullable
as FareEstimate,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,driver: freezed == driver ? _self.driver : driver // ignore: cast_nullable_to_non_nullable
as Driver?,driverEtaMinutes: freezed == driverEtaMinutes ? _self.driverEtaMinutes : driverEtaMinutes // ignore: cast_nullable_to_non_nullable
as int?,finalFare: freezed == finalFare ? _self.finalFare : finalFare // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get pickup {
  
  return $PlaceCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get destination {
  
  return $PlaceCopyWith<$Res>(_self.destination, (value) {
    return _then(_self.copyWith(destination: value));
  });
}/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FareEstimateCopyWith<$Res> get estimate {
  
  return $FareEstimateCopyWith<$Res>(_self.estimate, (value) {
    return _then(_self.copyWith(estimate: value));
  });
}/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DriverCopyWith<$Res>? get driver {
    if (_self.driver == null) {
    return null;
  }

  return $DriverCopyWith<$Res>(_self.driver!, (value) {
    return _then(_self.copyWith(driver: value));
  });
}
}


/// Adds pattern-matching-related methods to [Ride].
extension RidePatterns on Ride {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ride value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ride() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ride value)  $default,){
final _that = this;
switch (_that) {
case _Ride():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ride value)?  $default,){
final _that = this;
switch (_that) {
case _Ride() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @RideStatusConverter()  RideStatus status, @RideCategoryConverter()  RideCategory category,  Place pickup,  Place destination,  FareEstimate estimate,  DateTime createdAt,  Driver? driver,  int? driverEtaMinutes,  int? finalFare)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Ride() when $default != null:
return $default(_that.id,_that.status,_that.category,_that.pickup,_that.destination,_that.estimate,_that.createdAt,_that.driver,_that.driverEtaMinutes,_that.finalFare);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @RideStatusConverter()  RideStatus status, @RideCategoryConverter()  RideCategory category,  Place pickup,  Place destination,  FareEstimate estimate,  DateTime createdAt,  Driver? driver,  int? driverEtaMinutes,  int? finalFare)  $default,) {final _that = this;
switch (_that) {
case _Ride():
return $default(_that.id,_that.status,_that.category,_that.pickup,_that.destination,_that.estimate,_that.createdAt,_that.driver,_that.driverEtaMinutes,_that.finalFare);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @RideStatusConverter()  RideStatus status, @RideCategoryConverter()  RideCategory category,  Place pickup,  Place destination,  FareEstimate estimate,  DateTime createdAt,  Driver? driver,  int? driverEtaMinutes,  int? finalFare)?  $default,) {final _that = this;
switch (_that) {
case _Ride() when $default != null:
return $default(_that.id,_that.status,_that.category,_that.pickup,_that.destination,_that.estimate,_that.createdAt,_that.driver,_that.driverEtaMinutes,_that.finalFare);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Ride implements Ride {
  const _Ride({required this.id, @RideStatusConverter() required this.status, @RideCategoryConverter() required this.category, required this.pickup, required this.destination, required this.estimate, required this.createdAt, this.driver, this.driverEtaMinutes, this.finalFare});
  factory _Ride.fromJson(Map<String, dynamic> json) => _$RideFromJson(json);

@override final  String id;
@override@RideStatusConverter() final  RideStatus status;
@override@RideCategoryConverter() final  RideCategory category;
@override final  Place pickup;
@override final  Place destination;
/// The price shown when booking.
@override final  FareEstimate estimate;
@override final  DateTime createdAt;
@override final  Driver? driver;
/// Minutes until the driver reaches the pickup (while arriving).
@override final  int? driverEtaMinutes;
/// Set when the ride is completed.
@override final  int? finalFare;

/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RideCopyWith<_Ride> get copyWith => __$RideCopyWithImpl<_Ride>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RideToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ride&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.category, category) || other.category == category)&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.destination, destination) || other.destination == destination)&&(identical(other.estimate, estimate) || other.estimate == estimate)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.driver, driver) || other.driver == driver)&&(identical(other.driverEtaMinutes, driverEtaMinutes) || other.driverEtaMinutes == driverEtaMinutes)&&(identical(other.finalFare, finalFare) || other.finalFare == finalFare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,category,pickup,destination,estimate,createdAt,driver,driverEtaMinutes,finalFare);
}

@override
String toString() {
    return 'Ride(id: $id, status: $status, category: $category, pickup: $pickup, destination: $destination, estimate: $estimate, createdAt: $createdAt, driver: $driver, driverEtaMinutes: $driverEtaMinutes, finalFare: $finalFare)';
}


}

/// @nodoc
abstract mixin class _$RideCopyWith<$Res> implements $RideCopyWith<$Res> {
  factory _$RideCopyWith(_Ride value, $Res Function(_Ride) _then) = __$RideCopyWithImpl;
@override @useResult
$Res call({
 String id,@RideStatusConverter() RideStatus status,@RideCategoryConverter() RideCategory category, Place pickup, Place destination, FareEstimate estimate, DateTime createdAt, Driver? driver, int? driverEtaMinutes, int? finalFare
});


@override $PlaceCopyWith<$Res> get pickup;@override $PlaceCopyWith<$Res> get destination;@override $FareEstimateCopyWith<$Res> get estimate;@override $DriverCopyWith<$Res>? get driver;

}
/// @nodoc
class __$RideCopyWithImpl<$Res>
    implements _$RideCopyWith<$Res> {
  __$RideCopyWithImpl(this._self, this._then);

  final _Ride _self;
  final $Res Function(_Ride) _then;

/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? category = null,Object? pickup = null,Object? destination = null,Object? estimate = null,Object? createdAt = null,Object? driver = freezed,Object? driverEtaMinutes = freezed,Object? finalFare = freezed,}) {
  return _then(_Ride(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RideStatus,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as RideCategory,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as Place,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as Place,estimate: null == estimate ? _self.estimate : estimate // ignore: cast_nullable_to_non_nullable
as FareEstimate,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,driver: freezed == driver ? _self.driver : driver // ignore: cast_nullable_to_non_nullable
as Driver?,driverEtaMinutes: freezed == driverEtaMinutes ? _self.driverEtaMinutes : driverEtaMinutes // ignore: cast_nullable_to_non_nullable
as int?,finalFare: freezed == finalFare ? _self.finalFare : finalFare // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get pickup {
  
  return $PlaceCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get destination {
  
  return $PlaceCopyWith<$Res>(_self.destination, (value) {
    return _then(_self.copyWith(destination: value));
  });
}/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FareEstimateCopyWith<$Res> get estimate {
  
  return $FareEstimateCopyWith<$Res>(_self.estimate, (value) {
    return _then(_self.copyWith(estimate: value));
  });
}/// Create a copy of Ride
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DriverCopyWith<$Res>? get driver {
    if (_self.driver == null) {
    return null;
  }

  return $DriverCopyWith<$Res>(_self.driver!, (value) {
    return _then(_self.copyWith(driver: value));
  });
}
}

// dart format on
