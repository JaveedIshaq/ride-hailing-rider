// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fare_estimate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FareEstimate {

@RideCategoryConverter() RideCategory get category; int get fare; int get baseFare; int get distanceFare; int get timeFare; double get distanceKm; int get tripMinutes;/// Minutes until the nearest driver of this category reaches the pickup.
 int get driverEtaMinutes; double get surge;
/// Create a copy of FareEstimate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FareEstimateCopyWith<FareEstimate> get copyWith => _$FareEstimateCopyWithImpl<FareEstimate>(this as FareEstimate, _$identity);

  /// Serializes this FareEstimate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FareEstimate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FareEstimate&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.fare, _this.fare) || other.fare == _this.fare)&&(identical(other.baseFare, _this.baseFare) || other.baseFare == _this.baseFare)&&(identical(other.distanceFare, _this.distanceFare) || other.distanceFare == _this.distanceFare)&&(identical(other.timeFare, _this.timeFare) || other.timeFare == _this.timeFare)&&(identical(other.distanceKm, _this.distanceKm) || other.distanceKm == _this.distanceKm)&&(identical(other.tripMinutes, _this.tripMinutes) || other.tripMinutes == _this.tripMinutes)&&(identical(other.driverEtaMinutes, _this.driverEtaMinutes) || other.driverEtaMinutes == _this.driverEtaMinutes)&&(identical(other.surge, _this.surge) || other.surge == _this.surge));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FareEstimate;
  return Object.hash(runtimeType,_this.category,_this.fare,_this.baseFare,_this.distanceFare,_this.timeFare,_this.distanceKm,_this.tripMinutes,_this.driverEtaMinutes,_this.surge);
}

@override
String toString() {
  final _this = this as FareEstimate;
  return 'FareEstimate(category: ${_this.category}, fare: ${_this.fare}, baseFare: ${_this.baseFare}, distanceFare: ${_this.distanceFare}, timeFare: ${_this.timeFare}, distanceKm: ${_this.distanceKm}, tripMinutes: ${_this.tripMinutes}, driverEtaMinutes: ${_this.driverEtaMinutes}, surge: ${_this.surge})';
}


}

/// @nodoc
abstract mixin class $FareEstimateCopyWith<$Res>  {
  factory $FareEstimateCopyWith(FareEstimate value, $Res Function(FareEstimate) _then) = _$FareEstimateCopyWithImpl;
@useResult
$Res call({
@RideCategoryConverter() RideCategory category, int fare, int baseFare, int distanceFare, int timeFare, double distanceKm, int tripMinutes, int driverEtaMinutes, double surge
});




}
/// @nodoc
class _$FareEstimateCopyWithImpl<$Res>
    implements $FareEstimateCopyWith<$Res> {
  _$FareEstimateCopyWithImpl(this._self, this._then);

  final FareEstimate _self;
  final $Res Function(FareEstimate) _then;

/// Create a copy of FareEstimate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = null,Object? fare = null,Object? baseFare = null,Object? distanceFare = null,Object? timeFare = null,Object? distanceKm = null,Object? tripMinutes = null,Object? driverEtaMinutes = null,Object? surge = null,}) {
  return _then(FareEstimate(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as RideCategory,fare: null == fare ? _self.fare : fare // ignore: cast_nullable_to_non_nullable
as int,baseFare: null == baseFare ? _self.baseFare : baseFare // ignore: cast_nullable_to_non_nullable
as int,distanceFare: null == distanceFare ? _self.distanceFare : distanceFare // ignore: cast_nullable_to_non_nullable
as int,timeFare: null == timeFare ? _self.timeFare : timeFare // ignore: cast_nullable_to_non_nullable
as int,distanceKm: null == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double,tripMinutes: null == tripMinutes ? _self.tripMinutes : tripMinutes // ignore: cast_nullable_to_non_nullable
as int,driverEtaMinutes: null == driverEtaMinutes ? _self.driverEtaMinutes : driverEtaMinutes // ignore: cast_nullable_to_non_nullable
as int,surge: null == surge ? _self.surge : surge // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [FareEstimate].
extension FareEstimatePatterns on FareEstimate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FareEstimate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FareEstimate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FareEstimate value)  $default,){
final _that = this;
switch (_that) {
case _FareEstimate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FareEstimate value)?  $default,){
final _that = this;
switch (_that) {
case _FareEstimate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@RideCategoryConverter()  RideCategory category,  int fare,  int baseFare,  int distanceFare,  int timeFare,  double distanceKm,  int tripMinutes,  int driverEtaMinutes,  double surge)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FareEstimate() when $default != null:
return $default(_that.category,_that.fare,_that.baseFare,_that.distanceFare,_that.timeFare,_that.distanceKm,_that.tripMinutes,_that.driverEtaMinutes,_that.surge);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@RideCategoryConverter()  RideCategory category,  int fare,  int baseFare,  int distanceFare,  int timeFare,  double distanceKm,  int tripMinutes,  int driverEtaMinutes,  double surge)  $default,) {final _that = this;
switch (_that) {
case _FareEstimate():
return $default(_that.category,_that.fare,_that.baseFare,_that.distanceFare,_that.timeFare,_that.distanceKm,_that.tripMinutes,_that.driverEtaMinutes,_that.surge);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@RideCategoryConverter()  RideCategory category,  int fare,  int baseFare,  int distanceFare,  int timeFare,  double distanceKm,  int tripMinutes,  int driverEtaMinutes,  double surge)?  $default,) {final _that = this;
switch (_that) {
case _FareEstimate() when $default != null:
return $default(_that.category,_that.fare,_that.baseFare,_that.distanceFare,_that.timeFare,_that.distanceKm,_that.tripMinutes,_that.driverEtaMinutes,_that.surge);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FareEstimate implements FareEstimate {
  const _FareEstimate({@RideCategoryConverter() required this.category, required this.fare, required this.baseFare, required this.distanceFare, required this.timeFare, required this.distanceKm, required this.tripMinutes, required this.driverEtaMinutes, this.surge = 1.0});
  factory _FareEstimate.fromJson(Map<String, dynamic> json) => _$FareEstimateFromJson(json);

@override@RideCategoryConverter() final  RideCategory category;
@override final  int fare;
@override final  int baseFare;
@override final  int distanceFare;
@override final  int timeFare;
@override final  double distanceKm;
@override final  int tripMinutes;
/// Minutes until the nearest driver of this category reaches the pickup.
@override final  int driverEtaMinutes;
@override@JsonKey() final  double surge;

/// Create a copy of FareEstimate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FareEstimateCopyWith<_FareEstimate> get copyWith => __$FareEstimateCopyWithImpl<_FareEstimate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FareEstimateToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FareEstimate&&(identical(other.category, category) || other.category == category)&&(identical(other.fare, fare) || other.fare == fare)&&(identical(other.baseFare, baseFare) || other.baseFare == baseFare)&&(identical(other.distanceFare, distanceFare) || other.distanceFare == distanceFare)&&(identical(other.timeFare, timeFare) || other.timeFare == timeFare)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&(identical(other.tripMinutes, tripMinutes) || other.tripMinutes == tripMinutes)&&(identical(other.driverEtaMinutes, driverEtaMinutes) || other.driverEtaMinutes == driverEtaMinutes)&&(identical(other.surge, surge) || other.surge == surge));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,category,fare,baseFare,distanceFare,timeFare,distanceKm,tripMinutes,driverEtaMinutes,surge);
}

@override
String toString() {
    return 'FareEstimate(category: $category, fare: $fare, baseFare: $baseFare, distanceFare: $distanceFare, timeFare: $timeFare, distanceKm: $distanceKm, tripMinutes: $tripMinutes, driverEtaMinutes: $driverEtaMinutes, surge: $surge)';
}


}

/// @nodoc
abstract mixin class _$FareEstimateCopyWith<$Res> implements $FareEstimateCopyWith<$Res> {
  factory _$FareEstimateCopyWith(_FareEstimate value, $Res Function(_FareEstimate) _then) = __$FareEstimateCopyWithImpl;
@override @useResult
$Res call({
@RideCategoryConverter() RideCategory category, int fare, int baseFare, int distanceFare, int timeFare, double distanceKm, int tripMinutes, int driverEtaMinutes, double surge
});




}
/// @nodoc
class __$FareEstimateCopyWithImpl<$Res>
    implements _$FareEstimateCopyWith<$Res> {
  __$FareEstimateCopyWithImpl(this._self, this._then);

  final _FareEstimate _self;
  final $Res Function(_FareEstimate) _then;

/// Create a copy of FareEstimate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = null,Object? fare = null,Object? baseFare = null,Object? distanceFare = null,Object? timeFare = null,Object? distanceKm = null,Object? tripMinutes = null,Object? driverEtaMinutes = null,Object? surge = null,}) {
  return _then(_FareEstimate(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as RideCategory,fare: null == fare ? _self.fare : fare // ignore: cast_nullable_to_non_nullable
as int,baseFare: null == baseFare ? _self.baseFare : baseFare // ignore: cast_nullable_to_non_nullable
as int,distanceFare: null == distanceFare ? _self.distanceFare : distanceFare // ignore: cast_nullable_to_non_nullable
as int,timeFare: null == timeFare ? _self.timeFare : timeFare // ignore: cast_nullable_to_non_nullable
as int,distanceKm: null == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as double,tripMinutes: null == tripMinutes ? _self.tripMinutes : tripMinutes // ignore: cast_nullable_to_non_nullable
as int,driverEtaMinutes: null == driverEtaMinutes ? _self.driverEtaMinutes : driverEtaMinutes // ignore: cast_nullable_to_non_nullable
as int,surge: null == surge ? _self.surge : surge // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
