import 'dart:async';
import 'dart:math' as math;

import 'package:rider_app/core/realtime/ride_event.dart';
import 'package:rider_app/core/realtime/ride_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// An open connection: incoming messages and a way to close it.
typedef SocketConnection = ({Stream<dynamic> stream, void Function() close});

/// Opens a connection. Tests pass a fake one.
typedef SocketConnector = Future<SocketConnection> Function(Uri uri);

Future<SocketConnection> _webSocketConnector(Uri uri) async {
  final channel = WebSocketChannel.connect(uri);
  await channel.ready;
  return (stream: channel.stream, close: () => channel.sink.close());
}

/// The socket for BACKEND=rest (web_socket_channel).
///
/// When the connection drops unexpectedly it reconnects with exponential
/// backoff (1 s, 2 s, 4 s … up to 30 s) plus jitter, so thousands of phones
/// don't reconnect in the same second. After reconnecting it emits
/// [Reconnected]: events sent meanwhile are gone, so the app resyncs with
/// GET /rides/{id}. It never reconnects after [close] (closed on purpose).
class WsRideSocket implements RideSocket {
  WsRideSocket({
    required this.baseUri,
    required this.token,
    SocketConnector? connector,
    this.maxDelay = const Duration(seconds: 30),
    double Function()? jitter,
  }) : _connector = connector ?? _webSocketConnector,
       _jitter = jitter ?? math.Random().nextDouble;

  final Uri baseUri;
  final Future<String?> Function() token;
  final Duration maxDelay;
  final SocketConnector _connector;
  final double Function() _jitter;

  StreamController<RideEvent>? _out;
  SocketConnection? _conn;
  StreamSubscription<dynamic>? _sub;
  Timer? _retry;
  String? _rideId;
  int _attempt = 0;
  bool _closedByUs = true;
  bool _wasConnected = false;

  @override
  Stream<RideEvent> connect(String rideId) {
    _closeNow();
    _rideId = rideId;
    _closedByUs = false;
    _wasConnected = false;
    _attempt = 0;
    final out = _out = StreamController<RideEvent>.broadcast();
    _open();
    return out.stream;
  }

  /// 1 s, 2 s, 4 s, 8 s, 16 s, 30 s, 30 s … plus up to 20% jitter.
  Duration delayFor(int attempt) {
    final base = math.min(1000 * math.pow(2, attempt).toDouble(), maxDelay.inMilliseconds.toDouble());
    return Duration(milliseconds: (base * (1 + 0.2 * _jitter())).round());
  }

  Future<void> _open() async {
    final id = _rideId;
    if (_closedByUs || id == null) return;
    try {
      final uri = baseUri.replace(queryParameters: {
        ...baseUri.queryParameters,
        'ride_id': id,
        'token': ?await token(),
      });
      final conn = await _connector(uri);
      if (_closedByUs || id != _rideId) return conn.close();
      _conn = conn;
      _attempt = 0;
      if (_wasConnected) _out?.add(const Reconnected());
      _wasConnected = true;
      _sub = conn.stream.listen(
        (message) {
          final event = parseRideEvent(message);
          if (event != null) _out?.add(event);
        },
        onDone: _lost,
        onError: (Object _) => _lost(),
        cancelOnError: true,
      );
    } catch (_) {
      _scheduleRetry();
    }
  }

  void _lost() {
    if (_closedByUs) return;
    _sub = null;
    _conn = null;
    _out?.add(const ConnectionLost());
    _scheduleRetry();
  }

  void _scheduleRetry() {
    if (_closedByUs) return;
    _retry?.cancel();
    _retry = Timer(delayFor(_attempt++), _open);
  }

  @override
  Future<void> close() async => _closeNow();

  void _closeNow() {
    _closedByUs = true;
    _retry?.cancel();
    _sub?.cancel();
    _sub = null;
    _conn?.close();
    _conn = null;
    _out?.close();
    _out = null;
  }
}
