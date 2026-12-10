import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/config/env.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';
import 'package:rider_app/core/realtime/fake_ride_socket.dart';
import 'package:rider_app/core/realtime/ride_socket.dart';
import 'package:rider_app/core/realtime/ws_ride_socket.dart';
import 'package:rider_app/core/storage/secure_storage.dart';

/// Picks the socket from the BACKEND setting. Nothing else changes.
final rideSocketProvider = Provider<RideSocket>((ref) {
  final RideSocket socket = switch (Env.backend) {
    Backend.fake => FakeRideSocket(ref.watch(mockRideServerProvider)),
    Backend.rest => WsRideSocket(
      baseUri: Uri.parse(Env.wsUrl),
      token: ref.watch(secureStorageProvider).readToken,
    ),
  };
  ref.onDispose(socket.close);
  return socket;
});
