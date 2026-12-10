import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/core/network/mock_ride_server.dart';

/// True while the phone has a network interface (Wi-Fi or mobile).
///
/// Only a hint: Wi-Fi with a login page still counts as "online". The real
/// truth is the request result (NetworkException + Try again).
final networkOnlineProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool online(List<ConnectivityResult> r) => !r.contains(ConnectivityResult.none) && r.isNotEmpty;
  try {
    yield online(await connectivity.checkConnectivity());
    yield* connectivity.onConnectivityChanged.map(online);
  } catch (_) {
    // No plugin (tests, unsupported platform): assume online.
    yield true;
  }
});

/// What the offline banner shows: no network, or "offline" switched on in
/// the dev panel (fake mode).
final isOfflineProvider = Provider<bool>((ref) {
  final online = ref.watch(networkOnlineProvider).value ?? true;
  final simulated = ref.watch(mockFailureProvider) == MockFailure.offline;
  return !online || simulated;
});
