// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ride_flow_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RideFlowState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RideFlowState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RideFlowState()';
}


}

/// @nodoc
class $RideFlowStateCopyWith<$Res>  {
$RideFlowStateCopyWith(RideFlowState _, $Res Function(RideFlowState) __);
}


/// Adds pattern-matching-related methods to [RideFlowState].
extension RideFlowStatePatterns on RideFlowState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Idle value)?  idle,TResult Function( Estimating value)?  estimating,TResult Function( Estimated value)?  estimated,TResult Function( Booking value)?  booking,TResult Function( ActiveRide value)?  active,TResult Function( CompletedRide value)?  completed,TResult Function( Failed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Idle() when idle != null:
return idle(_that);case Estimating() when estimating != null:
return estimating(_that);case Estimated() when estimated != null:
return estimated(_that);case Booking() when booking != null:
return booking(_that);case ActiveRide() when active != null:
return active(_that);case CompletedRide() when completed != null:
return completed(_that);case Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Idle value)  idle,required TResult Function( Estimating value)  estimating,required TResult Function( Estimated value)  estimated,required TResult Function( Booking value)  booking,required TResult Function( ActiveRide value)  active,required TResult Function( CompletedRide value)  completed,required TResult Function( Failed value)  failed,}){
final _that = this;
switch (_that) {
case Idle():
return idle(_that);case Estimating():
return estimating(_that);case Estimated():
return estimated(_that);case Booking():
return booking(_that);case ActiveRide():
return active(_that);case CompletedRide():
return completed(_that);case Failed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Idle value)?  idle,TResult? Function( Estimating value)?  estimating,TResult? Function( Estimated value)?  estimated,TResult? Function( Booking value)?  booking,TResult? Function( ActiveRide value)?  active,TResult? Function( CompletedRide value)?  completed,TResult? Function( Failed value)?  failed,}){
final _that = this;
switch (_that) {
case Idle() when idle != null:
return idle(_that);case Estimating() when estimating != null:
return estimating(_that);case Estimated() when estimated != null:
return estimated(_that);case Booking() when booking != null:
return booking(_that);case ActiveRide() when active != null:
return active(_that);case CompletedRide() when completed != null:
return completed(_that);case Failed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( Place pickup,  Place destination)?  estimating,TResult Function( Place pickup,  Place destination,  List<FareEstimate> fares,  RideCategory selected)?  estimated,TResult Function( Estimated from)?  booking,TResult Function( Ride ride,  LatLng? driverPosition,  bool locationDelayed,  bool driverCancelled,  bool connectionLost,  bool cancelling,  AppException? error)?  active,TResult Function( Ride ride)?  completed,TResult Function( AppException error,  RideFlowState previous)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Idle() when idle != null:
return idle();case Estimating() when estimating != null:
return estimating(_that.pickup,_that.destination);case Estimated() when estimated != null:
return estimated(_that.pickup,_that.destination,_that.fares,_that.selected);case Booking() when booking != null:
return booking(_that.from);case ActiveRide() when active != null:
return active(_that.ride,_that.driverPosition,_that.locationDelayed,_that.driverCancelled,_that.connectionLost,_that.cancelling,_that.error);case CompletedRide() when completed != null:
return completed(_that.ride);case Failed() when failed != null:
return failed(_that.error,_that.previous);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( Place pickup,  Place destination)  estimating,required TResult Function( Place pickup,  Place destination,  List<FareEstimate> fares,  RideCategory selected)  estimated,required TResult Function( Estimated from)  booking,required TResult Function( Ride ride,  LatLng? driverPosition,  bool locationDelayed,  bool driverCancelled,  bool connectionLost,  bool cancelling,  AppException? error)  active,required TResult Function( Ride ride)  completed,required TResult Function( AppException error,  RideFlowState previous)  failed,}) {final _that = this;
switch (_that) {
case Idle():
return idle();case Estimating():
return estimating(_that.pickup,_that.destination);case Estimated():
return estimated(_that.pickup,_that.destination,_that.fares,_that.selected);case Booking():
return booking(_that.from);case ActiveRide():
return active(_that.ride,_that.driverPosition,_that.locationDelayed,_that.driverCancelled,_that.connectionLost,_that.cancelling,_that.error);case CompletedRide():
return completed(_that.ride);case Failed():
return failed(_that.error,_that.previous);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( Place pickup,  Place destination)?  estimating,TResult? Function( Place pickup,  Place destination,  List<FareEstimate> fares,  RideCategory selected)?  estimated,TResult? Function( Estimated from)?  booking,TResult? Function( Ride ride,  LatLng? driverPosition,  bool locationDelayed,  bool driverCancelled,  bool connectionLost,  bool cancelling,  AppException? error)?  active,TResult? Function( Ride ride)?  completed,TResult? Function( AppException error,  RideFlowState previous)?  failed,}) {final _that = this;
switch (_that) {
case Idle() when idle != null:
return idle();case Estimating() when estimating != null:
return estimating(_that.pickup,_that.destination);case Estimated() when estimated != null:
return estimated(_that.pickup,_that.destination,_that.fares,_that.selected);case Booking() when booking != null:
return booking(_that.from);case ActiveRide() when active != null:
return active(_that.ride,_that.driverPosition,_that.locationDelayed,_that.driverCancelled,_that.connectionLost,_that.cancelling,_that.error);case CompletedRide() when completed != null:
return completed(_that.ride);case Failed() when failed != null:
return failed(_that.error,_that.previous);case _:
  return null;

}
}

}

/// @nodoc


class Idle implements RideFlowState {
  const Idle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Idle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RideFlowState.idle()';
}


}




/// @nodoc


class Estimating implements RideFlowState {
  const Estimating({required this.pickup, required this.destination});
  

 final  Place pickup;
 final  Place destination;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EstimatingCopyWith<Estimating> get copyWith => _$EstimatingCopyWithImpl<Estimating>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Estimating&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.destination, destination) || other.destination == destination));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pickup,destination);
}

@override
String toString() {
    return 'RideFlowState.estimating(pickup: $pickup, destination: $destination)';
}


}

/// @nodoc
abstract mixin class $EstimatingCopyWith<$Res> implements $RideFlowStateCopyWith<$Res> {
  factory $EstimatingCopyWith(Estimating value, $Res Function(Estimating) _then) = _$EstimatingCopyWithImpl;
@useResult
$Res call({
 Place pickup, Place destination
});


$PlaceCopyWith<$Res> get pickup;$PlaceCopyWith<$Res> get destination;

}
/// @nodoc
class _$EstimatingCopyWithImpl<$Res>
    implements $EstimatingCopyWith<$Res> {
  _$EstimatingCopyWithImpl(this._self, this._then);

  final Estimating _self;
  final $Res Function(Estimating) _then;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? pickup = null,Object? destination = null,}) {
  return _then(Estimating(
pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as Place,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as Place,
  ));
}

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get pickup {
  
  return $PlaceCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get destination {
  
  return $PlaceCopyWith<$Res>(_self.destination, (value) {
    return _then(_self.copyWith(destination: value));
  });
}
}

/// @nodoc


class Estimated implements RideFlowState {
  const Estimated({required this.pickup, required this.destination, required  List<FareEstimate> fares, required this.selected}): _fares = fares;
  

 final  Place pickup;
 final  Place destination;
 final  List<FareEstimate> _fares;
 List<FareEstimate> get fares {
  if (_fares is EqualUnmodifiableListView) return _fares;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fares);
}

 final  RideCategory selected;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EstimatedCopyWith<Estimated> get copyWith => _$EstimatedCopyWithImpl<Estimated>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Estimated&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.destination, destination) || other.destination == destination)&&const DeepCollectionEquality().equals(other.fares, _fares)&&(identical(other.selected, selected) || other.selected == selected));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pickup,destination,const DeepCollectionEquality().hash(_fares),selected);
}

@override
String toString() {
    return 'RideFlowState.estimated(pickup: $pickup, destination: $destination, fares: $fares, selected: $selected)';
}


}

/// @nodoc
abstract mixin class $EstimatedCopyWith<$Res> implements $RideFlowStateCopyWith<$Res> {
  factory $EstimatedCopyWith(Estimated value, $Res Function(Estimated) _then) = _$EstimatedCopyWithImpl;
@useResult
$Res call({
 Place pickup, Place destination, List<FareEstimate> fares, RideCategory selected
});


$PlaceCopyWith<$Res> get pickup;$PlaceCopyWith<$Res> get destination;

}
/// @nodoc
class _$EstimatedCopyWithImpl<$Res>
    implements $EstimatedCopyWith<$Res> {
  _$EstimatedCopyWithImpl(this._self, this._then);

  final Estimated _self;
  final $Res Function(Estimated) _then;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? pickup = null,Object? destination = null,Object? fares = null,Object? selected = null,}) {
  return _then(Estimated(
pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as Place,destination: null == destination ? _self.destination : destination // ignore: cast_nullable_to_non_nullable
as Place,fares: null == fares ? _self._fares : fares // ignore: cast_nullable_to_non_nullable
as List<FareEstimate>,selected: null == selected ? _self.selected : selected // ignore: cast_nullable_to_non_nullable
as RideCategory,
  ));
}

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get pickup {
  
  return $PlaceCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PlaceCopyWith<$Res> get destination {
  
  return $PlaceCopyWith<$Res>(_self.destination, (value) {
    return _then(_self.copyWith(destination: value));
  });
}
}

/// @nodoc


class Booking implements RideFlowState {
  const Booking({required this.from});
  

 final  Estimated from;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingCopyWith<Booking> get copyWith => _$BookingCopyWithImpl<Booking>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Booking&&const DeepCollectionEquality().equals(other.from, from));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(from));
}

@override
String toString() {
    return 'RideFlowState.booking(from: $from)';
}


}

/// @nodoc
abstract mixin class $BookingCopyWith<$Res> implements $RideFlowStateCopyWith<$Res> {
  factory $BookingCopyWith(Booking value, $Res Function(Booking) _then) = _$BookingCopyWithImpl;
@useResult
$Res call({
 Estimated from
});




}
/// @nodoc
class _$BookingCopyWithImpl<$Res>
    implements $BookingCopyWith<$Res> {
  _$BookingCopyWithImpl(this._self, this._then);

  final Booking _self;
  final $Res Function(Booking) _then;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? from = freezed,}) {
  return _then(Booking(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as Estimated,
  ));
}


}

/// @nodoc


class ActiveRide implements RideFlowState {
  const ActiveRide({required this.ride, this.driverPosition, this.locationDelayed = false, this.driverCancelled = false, this.connectionLost = false, this.cancelling = false, this.error});
  

 final  Ride ride;
 final  LatLng? driverPosition;
/// No driver location for LOCATION_STALE_SECONDS (edge case 4).
@JsonKey() final  bool locationDelayed;
/// The driver cancelled after accepting; we're searching again (edge case 3).
@JsonKey() final  bool driverCancelled;
/// The live connection dropped; reconnecting.
@JsonKey() final  bool connectionLost;
/// A cancel request is in flight.
@JsonKey() final  bool cancelling;
/// A one-off error to show (for example "can't cancel").
 final  AppException? error;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActiveRideCopyWith<ActiveRide> get copyWith => _$ActiveRideCopyWithImpl<ActiveRide>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ActiveRide&&(identical(other.ride, ride) || other.ride == ride)&&(identical(other.driverPosition, driverPosition) || other.driverPosition == driverPosition)&&(identical(other.locationDelayed, locationDelayed) || other.locationDelayed == locationDelayed)&&(identical(other.driverCancelled, driverCancelled) || other.driverCancelled == driverCancelled)&&(identical(other.connectionLost, connectionLost) || other.connectionLost == connectionLost)&&(identical(other.cancelling, cancelling) || other.cancelling == cancelling)&&(identical(other.error, error) || other.error == error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ride,driverPosition,locationDelayed,driverCancelled,connectionLost,cancelling,error);
}

@override
String toString() {
    return 'RideFlowState.active(ride: $ride, driverPosition: $driverPosition, locationDelayed: $locationDelayed, driverCancelled: $driverCancelled, connectionLost: $connectionLost, cancelling: $cancelling, error: $error)';
}


}

/// @nodoc
abstract mixin class $ActiveRideCopyWith<$Res> implements $RideFlowStateCopyWith<$Res> {
  factory $ActiveRideCopyWith(ActiveRide value, $Res Function(ActiveRide) _then) = _$ActiveRideCopyWithImpl;
@useResult
$Res call({
 Ride ride, LatLng? driverPosition, bool locationDelayed, bool driverCancelled, bool connectionLost, bool cancelling, AppException? error
});


$RideCopyWith<$Res> get ride;$LatLngCopyWith<$Res>? get driverPosition;

}
/// @nodoc
class _$ActiveRideCopyWithImpl<$Res>
    implements $ActiveRideCopyWith<$Res> {
  _$ActiveRideCopyWithImpl(this._self, this._then);

  final ActiveRide _self;
  final $Res Function(ActiveRide) _then;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ride = null,Object? driverPosition = freezed,Object? locationDelayed = null,Object? driverCancelled = null,Object? connectionLost = null,Object? cancelling = null,Object? error = freezed,}) {
  return _then(ActiveRide(
ride: null == ride ? _self.ride : ride // ignore: cast_nullable_to_non_nullable
as Ride,driverPosition: freezed == driverPosition ? _self.driverPosition : driverPosition // ignore: cast_nullable_to_non_nullable
as LatLng?,locationDelayed: null == locationDelayed ? _self.locationDelayed : locationDelayed // ignore: cast_nullable_to_non_nullable
as bool,driverCancelled: null == driverCancelled ? _self.driverCancelled : driverCancelled // ignore: cast_nullable_to_non_nullable
as bool,connectionLost: null == connectionLost ? _self.connectionLost : connectionLost // ignore: cast_nullable_to_non_nullable
as bool,cancelling: null == cancelling ? _self.cancelling : cancelling // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppException?,
  ));
}

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RideCopyWith<$Res> get ride {
  
  return $RideCopyWith<$Res>(_self.ride, (value) {
    return _then(_self.copyWith(ride: value));
  });
}/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LatLngCopyWith<$Res>? get driverPosition {
    if (_self.driverPosition == null) {
    return null;
  }

  return $LatLngCopyWith<$Res>(_self.driverPosition!, (value) {
    return _then(_self.copyWith(driverPosition: value));
  });
}
}

/// @nodoc


class CompletedRide implements RideFlowState {
  const CompletedRide({required this.ride});
  

 final  Ride ride;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompletedRideCopyWith<CompletedRide> get copyWith => _$CompletedRideCopyWithImpl<CompletedRide>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CompletedRide&&(identical(other.ride, ride) || other.ride == ride));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ride);
}

@override
String toString() {
    return 'RideFlowState.completed(ride: $ride)';
}


}

/// @nodoc
abstract mixin class $CompletedRideCopyWith<$Res> implements $RideFlowStateCopyWith<$Res> {
  factory $CompletedRideCopyWith(CompletedRide value, $Res Function(CompletedRide) _then) = _$CompletedRideCopyWithImpl;
@useResult
$Res call({
 Ride ride
});


$RideCopyWith<$Res> get ride;

}
/// @nodoc
class _$CompletedRideCopyWithImpl<$Res>
    implements $CompletedRideCopyWith<$Res> {
  _$CompletedRideCopyWithImpl(this._self, this._then);

  final CompletedRide _self;
  final $Res Function(CompletedRide) _then;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ride = null,}) {
  return _then(CompletedRide(
ride: null == ride ? _self.ride : ride // ignore: cast_nullable_to_non_nullable
as Ride,
  ));
}

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RideCopyWith<$Res> get ride {
  
  return $RideCopyWith<$Res>(_self.ride, (value) {
    return _then(_self.copyWith(ride: value));
  });
}
}

/// @nodoc


class Failed implements RideFlowState {
  const Failed({required this.error, required this.previous});
  

 final  AppException error;
 final  RideFlowState previous;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FailedCopyWith<Failed> get copyWith => _$FailedCopyWithImpl<Failed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Failed&&(identical(other.error, error) || other.error == error)&&(identical(other.previous, previous) || other.previous == previous));
}


@override
int get hashCode {
    return Object.hash(runtimeType,error,previous);
}

@override
String toString() {
    return 'RideFlowState.failed(error: $error, previous: $previous)';
}


}

/// @nodoc
abstract mixin class $FailedCopyWith<$Res> implements $RideFlowStateCopyWith<$Res> {
  factory $FailedCopyWith(Failed value, $Res Function(Failed) _then) = _$FailedCopyWithImpl;
@useResult
$Res call({
 AppException error, RideFlowState previous
});


$RideFlowStateCopyWith<$Res> get previous;

}
/// @nodoc
class _$FailedCopyWithImpl<$Res>
    implements $FailedCopyWith<$Res> {
  _$FailedCopyWithImpl(this._self, this._then);

  final Failed _self;
  final $Res Function(Failed) _then;

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,Object? previous = null,}) {
  return _then(Failed(
error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppException,previous: null == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as RideFlowState,
  ));
}

/// Create a copy of RideFlowState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RideFlowStateCopyWith<$Res> get previous {
  
  return $RideFlowStateCopyWith<$Res>(_self.previous, (value) {
    return _then(_self.copyWith(previous: value));
  });
}
}

// dart format on
