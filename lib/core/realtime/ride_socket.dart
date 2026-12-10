import 'package:rider_app/core/realtime/ride_event.dart';

/// Live updates for one ride. Two versions, same contract:
/// - FakeRideSocket: listens to the in-app mock server (BACKEND=fake).
/// - WsRideSocket: a real WebSocket with auto-reconnect (BACKEND=rest).
/// The controller only knows this interface.
abstract interface class RideSocket {
  /// Starts listening to [rideId]. Closes any earlier connection first.
  Stream<RideEvent> connect(String rideId);

  /// Stops listening. No reconnect after this.
  Future<void> close();
}
