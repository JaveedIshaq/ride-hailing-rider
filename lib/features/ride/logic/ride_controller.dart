import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/config/env.dart';
import 'package:rider_app/core/error/app_exception.dart';
import 'package:rider_app/core/realtime/ride_event.dart';
import 'package:rider_app/core/realtime/ride_socket.dart';
import 'package:rider_app/core/realtime/ride_socket_provider.dart';
import 'package:rider_app/features/ride/data/model/driver.dart';
import 'package:rider_app/features/ride/data/model/place.dart';
import 'package:rider_app/features/ride/data/model/ride.dart';
import 'package:rider_app/features/ride/data/repository/ride_repository.dart';
import 'package:rider_app/features/ride/domain/fare_calculator.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';
import 'package:rider_app/features/ride/logic/active_ride_store.dart';
import 'package:rider_app/features/ride/logic/ride_flow_state.dart';
import 'package:uuid/uuid.dart';

/// How long without a driver location before "location delayed".
final locationStaleAfterProvider = Provider<Duration>(
  (ref) => Duration(seconds: Env.locationStaleSeconds),
);

/// The brain of the ride flow. Screens only read [RideFlowState] and call
/// these methods; all decisions live here and in the domain layer.
///
/// Rules it keeps:
/// - Status changes go through RideStatus.canMoveTo(): late, repeated or
///   out-of-order socket events are ignored.
/// - One booking at a time (in-flight guard), and one Idempotency-Key per
///   booking attempt, reused by "Try again".
/// - The server wins: on reconnect, resume and errors, GET /rides/{id}
///   replaces local state.
class RideController extends Notifier<RideFlowState> {
  late RideRepository _repo;
  late RideSocket _socket;
  late ActiveRideStore _store;
  late Duration _staleAfter;

  StreamSubscription<RideEvent>? _events;
  Timer? _watchdog;
  bool _bookingInFlight = false;

  /// The Idempotency-Key of the current booking attempt. Kept after a
  /// failure (the ride may exist; Try again must not create a second one),
  /// cleared after success or when the trip details change.
  String? _bookingKey;

  @override
  RideFlowState build() {
    _repo = ref.watch(rideRepositoryProvider);
    _socket = ref.watch(rideSocketProvider);
    _store = ref.watch(activeRideStoreProvider);
    _staleAfter = ref.watch(locationStaleAfterProvider);
    ref.onDispose(_stopLive);
    return const RideFlowState.idle();
  }

  /// Used by tests to see the key of the current attempt.
  String? get bookingKey => _bookingKey;

  // ---- Before booking ----

  Future<void> estimate(Place pickup, Place destination) async {
    _bookingKey = null; // new trip details = a new booking attempt
    final asked = RideFlowState.estimating(pickup: pickup, destination: destination);
    state = asked;
    try {
      final fares = await _repo.estimate(
        pickup: pickup.location,
        destination: destination.location,
      );
      if (state != asked) return; // the rider moved on meanwhile
      if (fares.isEmpty) throw const NoDriversException();
      final mini = fares.any((f) => f.category == RideCategory.mini);
      state = RideFlowState.estimated(
        pickup: pickup,
        destination: destination,
        fares: fares,
        selected: mini ? RideCategory.mini : fares.first.category,
      );
    } on AppException catch (e) {
      if (state == asked) state = RideFlowState.failed(error: e, previous: asked);
    }
  }

  void selectCategory(RideCategory category) {
    final s = state;
    if (s is! Estimated || s.selected == category) return;
    _bookingKey = null;
    state = s.copyWith(selected: category);
  }

  // ---- Booking (edge cases 1 and 2) ----

  Future<void> book() async {
    final s = state;
    // In-flight guard: a second tap while booking does nothing.
    if (_bookingInFlight || s is! Estimated) return;
    _bookingInFlight = true;
    final key = _bookingKey ??= const Uuid().v4();
    state = RideFlowState.booking(from: s);
    try {
      final ride = await _repo.createRide(
        pickup: s.pickup,
        destination: s.destination,
        category: s.selected,
        idempotencyKey: key,
      );
      _bookingKey = null;
      await _startTracking(ride);
    } on AppException catch (e) {
      // Keep the key: the ride may have been created and only the answer lost.
      state = RideFlowState.failed(error: e, previous: RideFlowState.booking(from: s));
    } finally {
      _bookingInFlight = false;
    }
  }

  /// "Try again" on an error: repeats what failed (booking reuses its key).
  Future<void> retry() async {
    final s = state;
    if (s is! Failed) return;
    switch (s.previous) {
      case Estimating(:final pickup, :final destination):
        await estimate(pickup, destination);
      case Booking(:final from):
        state = from;
        await book();
      default:
        state = s.previous;
    }
  }

  /// "Back" on an error.
  void dismissError() {
    final s = state;
    if (s is! Failed) return;
    state = switch (s.previous) {
      Booking(:final from) => from,
      Estimating() => const RideFlowState.idle(),
      final other => other,
    };
  }

  /// Back from the fare list to choosing places.
  void reset() {
    if (state is ActiveRide || state is Booking) return;
    _bookingKey = null;
    state = const RideFlowState.idle();
  }

  // ---- Active ride ----

  Future<void> _startTracking(Ride ride) async {
    await _store.save(ride.id);
    state = RideFlowState.active(ride: ride, driverPosition: ride.driver?.location);
    _listen(ride.id);
    if (ride.status.hasDriver) _restartWatchdog();
  }

  void _listen(String rideId) {
    _events?.cancel();
    _events = _socket.connect(rideId).listen(_onEvent);
  }

  void _onEvent(RideEvent event) {
    final s = state;
    if (s is! ActiveRide) return;
    switch (event) {
      case StatusChanged(:final status, :final driver, :final driverEtaMinutes, :final finalFare):
        _applyStatus(s, status, driver: driver, eta: driverEtaMinutes, finalFare: finalFare);
      case DriverLocation(:final position, :final driverEtaMinutes):
        if (!s.ride.status.hasDriver) return; // late location from a cancelled driver
        state = s.copyWith(
          driverPosition: position,
          locationDelayed: false,
          ride: s.ride.copyWith(driverEtaMinutes: driverEtaMinutes ?? s.ride.driverEtaMinutes),
        );
        _restartWatchdog();
      case ConnectionLost():
        state = s.copyWith(connectionLost: true);
      case Reconnected():
        state = s.copyWith(connectionLost: false);
        unawaited(resync());
    }
  }

  void _applyStatus(
    ActiveRide s,
    RideStatus status, {
    required Driver? driver,
    int? eta,
    int? finalFare,
  }) {
    final current = s.ride.status;
    // The ONE rule: only allowed moves. Late, repeated-old or out-of-order
    // events are dropped, so a completed ride never shows "arriving" again.
    if (!current.canMoveTo(status)) return;

    if (status == RideStatus.completed) {
      _finish(s.ride.copyWith(status: status, finalFare: finalFare ?? s.ride.estimate.fare));
      return;
    }
    if (status == RideStatus.cancelled) {
      _endCancelled();
      return;
    }
    // Plan A: the driver cancelled after accepting -> back to searching.
    final driverLeft = status == RideStatus.searching && current.hasDriver;
    final ride = s.ride.copyWith(
      status: status,
      driver: status.hasDriver ? driver ?? s.ride.driver : null,
      driverEtaMinutes: status.hasDriver ? eta ?? s.ride.driverEtaMinutes : null,
    );
    state = s.copyWith(
      ride: ride,
      driverCancelled: driverLeft || (s.driverCancelled && status == RideStatus.searching),
      driverPosition: status.hasDriver ? s.driverPosition ?? ride.driver?.location : null,
      locationDelayed: status.hasDriver && s.locationDelayed,
      error: null,
    );
    status.hasDriver ? _restartWatchdog() : _watchdog?.cancel();
  }

  /// "Keep searching" on the driver-cancelled notice.
  void keepSearching() {
    final s = state;
    if (s is ActiveRide) state = s.copyWith(driverCancelled: false);
  }

  /// Edge case 7: cancel only when the status allows it; if the server says
  /// 409 (the ride finished meanwhile) show why and resync.
  Future<void> cancel() async {
    final s = state;
    if (s is! ActiveRide || s.cancelling) return;
    if (!s.ride.status.canCancel) {
      state = s.copyWith(error: const RideNotCancellableException());
      return;
    }
    state = s.copyWith(cancelling: true, error: null);
    try {
      final ride = await _repo.cancelRide(s.ride.id);
      if (ride.status == RideStatus.cancelled) {
        _endCancelled();
      } else {
        _applyServerRide(ride);
      }
    } on AppException catch (e) {
      final now = state;
      if (now is ActiveRide) state = now.copyWith(cancelling: false, error: e);
      if (e is RideNotCancellableException) await resync();
    }
  }

  void clearError() {
    final s = state;
    if (s is ActiveRide) state = s.copyWith(error: null);
  }

  /// The server wins: replace local state with GET /rides/{id}.
  Future<void> resync() async {
    final s = state;
    if (s is! ActiveRide) return;
    try {
      _applyServerRide(await _repo.getRide(s.ride.id));
    } on AppException {
      // Keep what we have; the next event, resume or reconnect tries again.
    }
  }

  void _applyServerRide(Ride ride) {
    switch (ride.status) {
      case RideStatus.completed:
        _finish(ride);
      case RideStatus.cancelled:
        _endCancelled();
      default:
        final s = state;
        final prev = s is ActiveRide ? s : null;
        final driverLeft = prev != null && prev.ride.status.hasDriver && ride.status == RideStatus.searching;
        state = RideFlowState.active(
          ride: ride,
          driverPosition: ride.driver?.location,
          driverCancelled: driverLeft || (prev?.driverCancelled ?? false) && ride.status == RideStatus.searching,
          error: prev?.error,
        );
        ride.status.hasDriver ? _restartWatchdog() : _watchdog?.cancel();
    }
  }

  /// On launch: continue a ride the app was tracking before it was killed.
  Future<void> restore() async {
    final id = _store.read();
    if (id == null || state is! Idle) return;
    try {
      final ride = await _repo.getRide(id);
      if (ride.status.isFinal) {
        await _store.clear();
      } else {
        await _startTracking(ride);
      }
    } on AppException {
      // No connection or ride gone: start fresh; the id stays for next time.
    }
  }

  /// "Done" on the summary.
  Future<void> finishSummary() async {
    if (state is! CompletedRide) return;
    await _store.clear();
    state = const RideFlowState.idle();
  }

  // ---- App lifecycle (edge case 5) ----

  /// The app went to the background: drop the live connection.
  void onAppPaused() {
    _events?.cancel();
    _events = null;
    _watchdog?.cancel();
    unawaited(_socket.close());
  }

  /// Back in the foreground: missed events are gone, so resync, then listen again.
  Future<void> onAppResumed() async {
    final s = state;
    if (s is! ActiveRide) return;
    await resync();
    final now = state;
    if (now is ActiveRide) _listen(now.ride.id);
  }

  // ---- Helpers ----

  void _restartWatchdog() {
    _watchdog?.cancel();
    _watchdog = Timer(_staleAfter, () {
      final s = state;
      if (s is ActiveRide && s.ride.status.hasDriver) state = s.copyWith(locationDelayed: true);
    });
  }

  void _finish(Ride ride) {
    _stopLive();
    state = RideFlowState.completed(ride: ride);
  }

  void _endCancelled() {
    _stopLive();
    unawaited(_store.clear());
    state = const RideFlowState.idle();
  }

  void _stopLive() {
    _watchdog?.cancel();
    _events?.cancel();
    _events = null;
    unawaited(_socket.close());
  }
}

final rideControllerProvider = NotifierProvider<RideController, RideFlowState>(
  RideController.new,
);
