import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rider_app/core/realtime/ride_event.dart';
import 'package:rider_app/core/realtime/ws_ride_socket.dart';
import 'package:rider_app/features/ride/domain/ride_status.dart';

void main() {
  test('backoff: 1 s, 2 s, 4 s … capped at 30 s', () {
    final s = WsRideSocket(baseUri: Uri.parse('ws://x'), token: () async => 't', jitter: () => 0);
    expect([for (var i = 0; i < 7; i++) s.delayFor(i).inSeconds], [1, 2, 4, 8, 16, 30, 30]);
  });

  test('parses events; drops unknown messages instead of crashing', () {
    expect(parseRideEvent('{"type":"status","status":"driver_arriving"}'), isA<StatusChanged>());
    expect(parseRideEvent('{"type":"location","lat":1,"lng":2,"at":"2026-12-10T10:00:00Z"}'), isA<DriverLocation>());
    expect(parseRideEvent('{"type":"status","status":"flying"}'), isNull);
    expect(parseRideEvent('not json'), isNull);
  });

  test('drop -> ConnectionLost, reconnect with backoff -> Reconnected; sends token + ride id', () {
    fakeAsync((async) {
      final uris = <Uri>[];
      final servers = <StreamController<String>>[];
      var failNext = 0;
      final socket = WsRideSocket(
        baseUri: Uri.parse('ws://rides.test/ws'),
        token: () async => 'tok',
        jitter: () => 0,
        connector: (uri) async {
          uris.add(uri);
          if (failNext > 0) {
            failNext--;
            throw Exception('refused');
          }
          final c = StreamController<String>();
          servers.add(c);
          return (stream: c.stream, close: () => c.close());
        },
      );
      final events = <RideEvent>[];
      socket.connect('ride_9').listen(events.add);
      async.flushMicrotasks();
      expect(uris.single.queryParameters, {'ride_id': 'ride_9', 'token': 'tok'});

      servers.last.add('{"type":"status","status":"searching"}');
      async.flushMicrotasks();
      expect((events.last as StatusChanged).status, RideStatus.searching);

      failNext = 1;
      servers.last.close(); // unexpected drop
      async.flushMicrotasks();
      expect(events.last, isA<ConnectionLost>());

      async.elapse(const Duration(seconds: 1)); // 1st try fails
      expect(uris, hasLength(2));
      async.elapse(const Duration(milliseconds: 1999));
      expect(uris, hasLength(2)); // waits 2 s before the next try
      async.elapse(const Duration(milliseconds: 1));
      expect(uris, hasLength(3));
      expect(events.last, isA<Reconnected>());

      socket.close();
      async.elapse(const Duration(minutes: 1));
      expect(uris, hasLength(3)); // closed on purpose: no reconnect
    });
  });
}
