import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/core/storage/shared_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the active ride's id, so if the OS kills the app the next
/// launch can fetch the ride from the server and continue tracking.
/// Only the id: a saved ride would be stale; the server has the truth.
class ActiveRideStore {
  const ActiveRideStore(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'active_ride_id';

  String? read() => _prefs.getString(_key);

  Future<void> save(String id) => _prefs.setString(_key, id);

  Future<void> clear() => _prefs.remove(_key);
}

final activeRideStoreProvider = Provider<ActiveRideStore>(
  (ref) => ActiveRideStore(ref.watch(sharedPreferencesProvider)),
);
