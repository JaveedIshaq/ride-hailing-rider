import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/features/ride/data/model/fare_estimate.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';
import 'package:rider_app/features/ride/data/model/place.dart';
import 'package:rider_app/features/ride/data/model/ride.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';

part 'ride_flow_state.freezed.dart';

/// Where the rider is in the booking flow. The app is in exactly ONE of these
/// at a time, and each carries only the data that makes sense for it, so
/// "loading + error + ride" all at once can't be written. The UI switches
/// over it; a new state that a screen forgets won't compile.
///
/// Not to be confused with RideStatus: that is the ride's life on the
/// server. [ActiveRide] wraps a Ride whose status moves inside it.
@freezed
sealed class RideFlowState with _$RideFlowState {
  /// Choosing pickup and destination.
  const factory RideFlowState.idle() = Idle;

  /// Loading prices.
  const factory RideFlowState.estimating({
    required Place pickup,
    required Place destination,
  }) = Estimating;

  /// Prices loaded; the rider picks a category.
  const factory RideFlowState.estimated({
    required Place pickup,
    required Place destination,
    required List<FareEstimate> fares,
    required RideCategory selected,
  }) = Estimated;

  /// Book tapped, waiting for the server.
  const factory RideFlowState.booking({required Estimated from}) = Booking;

  /// A ride exists: searching, driver on the way, or on the trip.
  const factory RideFlowState.active({
    required Ride ride,
    LatLng? driverPosition,
    /// No driver location for LOCATION_STALE_SECONDS (edge case 4).
    @Default(false) bool locationDelayed,
    /// The driver cancelled after accepting; we're searching again (edge case 3).
    @Default(false) bool driverCancelled,
    /// The live connection dropped; reconnecting.
    @Default(false) bool connectionLost,
    /// A cancel request is in flight.
    @Default(false) bool cancelling,
    /// A one-off error to show (for example "can't cancel").
    AppException? error,
  }) = ActiveRide;

  /// The trip finished: show the summary.
  const factory RideFlowState.completed({required Ride ride}) = CompletedRide;

  /// A request failed. [previous] says what to retry.
  const factory RideFlowState.failed({
    required AppException error,
    required RideFlowState previous,
  }) = Failed;
}

extension EstimatedX on Estimated {
  FareEstimate get selectedFare => fares.firstWhere((f) => f.category == selected);
}
