import 'dart:async';

import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/core/realtime/ride_event.dart';
import 'package:rider_app/core/realtime/ride_socket.dart';

/// The socket for BACKEND=fake. It listens to the mock server's event
/// stream, like a WebSocket listens to a real server. While closed or
/// "dropped", events are missed, exactly like a real socket.
class FakeRideSocket implements RideSocket {
  FakeRideSocket(this._server);

  final MockRideServer _server;
  StreamSubscription<RideEvent>? _sub;
  StreamController<RideEvent>? _out;
  bool _dropped = false;
  Timer? _dropTimer;

  @override
  Stream<RideEvent> connect(String rideId) {
    _closeNow();
    final out = _out = StreamController<RideEvent>.broadcast();
    _sub = _server.eventsFor(rideId).listen((e) {
      if (!_dropped) out.add(e);
    });
    return out.stream;
  }

  /// Dev panel / tests: the connection drops for [duration]. Events sent in
  /// that time are lost, then Reconnected tells the app to resync.
  void simulateDrop(Duration duration) {
    final out = _out;
    if (out == null || _dropped) return;
    _dropped = true;
    out.add(const ConnectionLost());
    _dropTimer = Timer(duration, () {
      _dropped = false;
      if (!out.isClosed) out.add(const Reconnected());
    });
  }

  @override
  Future<void> close() async => _closeNow();

  void _closeNow() {
    _dropTimer?.cancel();
    _dropped = false;
    _sub?.cancel();
    _sub = null;
    _out?.close();
    _out = null;
  }
}
