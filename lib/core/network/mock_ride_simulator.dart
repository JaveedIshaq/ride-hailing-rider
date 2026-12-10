import 'dart:async';

import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/core/realtime/ride_event.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';
import 'package:rider_app/features/ride/data/model/ride.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

/// Scenarios the dev panel and tests can switch on. Each one fires once per ride.
class SimScenario {
  /// Edge case 3: the driver cancels while on the way to the pickup.
  bool driverCancels = false;

  /// Edge case 4: driver location updates stop for 15 ticks.
  bool locationStops = false;

  /// Late and repeated events (an old status sent again after a newer one).
  bool duplicateEvents = false;
}

/// The "drivers" of the mock backend. After a ride is created it moves the
/// ride along on the SERVER, one tick at a time, and broadcasts events:
///
///   requested → searching (3 ticks) → driver_assigned (2) → driver_arriving
///   (driver drives to the pickup, 8 ticks) → started (drives to the
///   destination, 10 ticks) → completed
///
/// Because the server owns the ride, GET /rides/{id} always returns the
/// truth, even when the app missed events (socket closed, app paused).
class MockRideSimulator {
  MockRideSimulator(this._server, {this.tick = const Duration(seconds: 1)});

  final MockRideServer _server;
  final Duration tick;
  final scenario = SimScenario();
  final _running = <String, Timer>{};

  static const searchTicks = 3;
  static const assignedTicks = 2;
  static const toPickupSteps = 8;
  static const toDestinationSteps = 10;
  static const silentTicks = 15;

  void start(Ride ride) {
    _running[ride.id]?.cancel();
    final run = _Run(ride.id, driverCancels: scenario.driverCancels, locationStops: scenario.locationStops, duplicates: scenario.duplicateEvents);
    _running[ride.id] = Timer.periodic(tick, (t) {
      if (!_step(run)) {
        t.cancel();
        _running.remove(ride.id);
      }
    });
  }

  void dispose() {
    for (final t in _running.values) {
      t.cancel();
    }
    _running.clear();
  }

  /// One tick. Returns false when the ride is finished.
  bool _step(_Run run) {
    final ride = _server.ride(run.id);
    if (ride == null || ride.status.isFinal) return false;
    run.ticks++;

    switch (ride.status) {
      case RideStatus.requested:
        _status(run, ride.copyWith(status: RideStatus.searching));

      case RideStatus.searching:
        if (run.ticks - run.phaseStart < searchTicks) break;
        final driver = _server.newDriver(ride.pickup.location, seed: run.driverSeed++);
        _status(run, ride.copyWith(
          status: RideStatus.driverAssigned,
          driver: driver,
          driverEtaMinutes: ride.estimate.driverEtaMinutes,
        ));
        _location(run, ride.id, driver.location, ride.estimate.driverEtaMinutes);

      case RideStatus.driverAssigned:
        if (run.ticks - run.phaseStart < assignedTicks) break;
        run.from = ride.driver!.location;
        run.step = 0;
        _status(run, ride.copyWith(status: RideStatus.driverArriving));

      case RideStatus.driverArriving:
        if (run.driverCancels && run.step == 3) {
          run.driverCancels = false;
          _status(run, ride.copyWith(status: RideStatus.searching, driver: null, driverEtaMinutes: null));
          break;
        }
        if (run.silentUntil > run.ticks) break; // driver's phone went quiet
        if (run.locationStops && run.step == 2) {
          run.locationStops = false;
          run.silentUntil = run.ticks + silentTicks;
          break;
        }
        run.step++;
        if (run.step >= toPickupSteps) {
          final atPickup = ride.driver!.copyWith(location: ride.pickup.location);
          run.from = ride.pickup.location;
          run.step = 0;
          _status(run, ride.copyWith(status: RideStatus.started, driver: atPickup, driverEtaMinutes: null));
          _location(run, ride.id, atPickup.location, null);
          break;
        }
        final pos = _lerp(run.from, ride.pickup.location, run.step / toPickupSteps);
        final eta = ((toPickupSteps - run.step) / 2).ceil();
        _server.saveRide(ride.copyWith(driver: ride.driver!.copyWith(location: pos), driverEtaMinutes: eta));
        _location(run, ride.id, pos, eta);

      case RideStatus.started:
        run.step++;
        if (run.step >= toDestinationSteps) {
          final atEnd = ride.driver!.copyWith(location: ride.destination.location);
          _status(run, ride.copyWith(status: RideStatus.completed, driver: atEnd, finalFare: ride.estimate.fare));
          return false;
        }
        final pos = _lerp(run.from, ride.destination.location, run.step / toDestinationSteps);
        _server.saveRide(ride.copyWith(driver: ride.driver!.copyWith(location: pos)));
        _location(run, ride.id, pos, null);

      case RideStatus.completed || RideStatus.cancelled:
        return false;
    }
    return true;
  }

  void _status(_Run run, Ride ride) {
    _server.saveRide(ride);
    run.phaseStart = run.ticks;
    final event = StatusChanged(
      ride.status,
      driver: ride.driver,
      driverEtaMinutes: ride.driverEtaMinutes,
      finalFare: ride.finalFare,
    );
    _server.emit(ride.id, event);
    // A late copy of the previous status after the new one: the app must ignore it.
    if (run.duplicates && run.lastStatus != null) {
      _server.emit(ride.id, run.lastStatus!);
      _server.emit(ride.id, event);
    }
    run.lastStatus = event;
  }

  void _location(_Run run, String id, LatLng pos, int? eta) =>
      _server.emit(id, DriverLocation(pos, DateTime.now().toUtc(), driverEtaMinutes: eta));

  static LatLng _lerp(LatLng a, LatLng b, double t) =>
      LatLng(lat: a.lat + (b.lat - a.lat) * t, lng: a.lng + (b.lng - a.lng) * t);
}

class _Run {
  _Run(this.id, {required this.driverCancels, required this.locationStops, required this.duplicates});

  final String id;
  bool driverCancels;
  bool locationStops;
  final bool duplicates;
  int ticks = 0;
  int phaseStart = 0;
  int step = 0;
  int silentUntil = 0;
  int driverSeed = 1;
  LatLng from = const LatLng(lat: 0, lng: 0);
  StatusChanged? lastStatus;
}
