/// The life of one ride. The ONLY place that decides which status may
/// follow which. The controller, the mock server and the tests all use it,
/// so the app can't show an impossible state (for example "completed"
/// and then "driver arriving" because a late event came in).
enum RideStatus {
  requested('requested'),
  searching('searching'),
  driverAssigned('driver_assigned'),
  driverArriving('driver_arriving'),
  started('started'),
  completed('completed'),
  cancelled('cancelled');

  const RideStatus(this.wire);

  /// The name the API and the WebSocket use.
  final String wire;

  static RideStatus fromWire(String value) => RideStatus.values.firstWhere(
    (s) => s.wire == value,
    orElse: () => throw FormatException('Unknown ride status: $value'),
  );

  static const _next = <RideStatus, Set<RideStatus>>{
    requested: {searching, cancelled},
    searching: {driverAssigned, cancelled},
    // A driver may cancel after accepting: the ride goes back to searching.
    driverAssigned: {driverArriving, started, searching, cancelled},
    driverArriving: {started, searching, cancelled},
    started: {completed},
    completed: {},
    cancelled: {},
  };

  /// True when the ride may move from this status to [next].
  /// Staying in the same status is allowed (a repeated event changes nothing).
  bool canMoveTo(RideStatus next) => next == this || _next[this]!.contains(next);

  /// The rider may cancel only before the trip starts.
  bool get canCancel => switch (this) {
    requested || searching || driverAssigned || driverArriving => true,
    started || completed || cancelled => false,
  };

  /// No more changes can happen.
  bool get isFinal => this == completed || this == cancelled;

  /// A driver is attached to the ride.
  bool get hasDriver => this == driverAssigned || this == driverArriving || this == started;
}
