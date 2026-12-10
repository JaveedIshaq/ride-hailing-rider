import 'dart:convert';

import 'package:rider_app/features/ride/data/model/driver.dart';
import 'package:rider_app/features/ride/data/model/lat_lng.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

/// What the ride socket can tell the app. Sealed: a `switch` over events must
/// handle every type, so a new event can't be forgotten.
sealed class RideEvent {
  const RideEvent();
}

/// The ride moved to [status]. [driver] is set while a driver is attached.
class StatusChanged extends RideEvent {
  const StatusChanged(this.status, {this.driver, this.driverEtaMinutes, this.finalFare});

  final RideStatus status;
  final Driver? driver;
  final int? driverEtaMinutes;
  final int? finalFare;
}

/// The driver's position at time [at].
class DriverLocation extends RideEvent {
  const DriverLocation(this.position, this.at, {this.driverEtaMinutes});

  final LatLng position;
  final DateTime at;
  final int? driverEtaMinutes;
}

/// The socket dropped. Events may be missed until [Reconnected].
class ConnectionLost extends RideEvent {
  const ConnectionLost();
}

/// The socket is back. Missed events are gone: the app must resync with
/// GET /rides/{id}.
class Reconnected extends RideEvent {
  const Reconnected();
}

/// Reads one socket message:
///   {"type":"status","status":"driver_assigned","driver":{...},"driver_eta_minutes":4}
///   {"type":"location","lat":33.5,"lng":73.1,"at":"2026-12-10T10:00:00Z"}
/// Returns null for anything we don't understand: the message is dropped,
/// the app doesn't crash.
RideEvent? parseRideEvent(Object? message) {
  try {
    final json = (message is String ? jsonDecode(message) : message) as Map<String, dynamic>;
    return switch (json['type']) {
      'status' => StatusChanged(
        RideStatus.fromWire(json['status'] as String),
        driver: json['driver'] == null
            ? null
            : Driver.fromJson(json['driver'] as Map<String, dynamic>),
        driverEtaMinutes: json['driver_eta_minutes'] as int?,
        finalFare: json['final_fare'] as int?,
      ),
      'location' => DriverLocation(
        LatLng(lat: (json['lat'] as num).toDouble(), lng: (json['lng'] as num).toDouble()),
        DateTime.parse(json['at'] as String),
        driverEtaMinutes: json['driver_eta_minutes'] as int?,
      ),
      _ => null,
    };
  } catch (_) {
    return null;
  }
}
