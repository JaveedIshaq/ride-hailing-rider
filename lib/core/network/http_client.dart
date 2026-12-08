import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rider_app/config/env.dart';
import 'package:rider_app/core/storage/secure_storage.dart';

/// Builds the one Dio the app uses for the REST backend (docs/api-contract.md).
///
/// - Every request sends and asks for JSON.
/// - An interceptor adds `Authorization: Bearer <token>` when a token is saved.
/// - [onUnauthorized] runs when a request that sent a token gets 401:
///   the token no longer works, so the session has ended.
Dio createHttpClient({
  required String baseUrl,
  required SecureStorage storage,
  void Function()? onUnauthorized,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      headers: {Headers.acceptHeader: Headers.jsonContentType},
    ),
  );
  dio.interceptors.add(_AuthInterceptor(storage, onUnauthorized));
  return dio;
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._storage, this._onUnauthorized);

  final SecureStorage _storage;
  final void Function()? _onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.readToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // A wrong password on login is also 401, but login sends no token.
    final sentToken = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && sentToken) _onUnauthorized?.call();
    handler.next(err);
  }
}

/// Emits when a request with a token gets 401: the session has ended.
/// RestAuthApi listens to it.
final unauthorizedEventsProvider = Provider<StreamController<void>>((ref) {
  final events = StreamController<void>.broadcast();
  ref.onDispose(events.close);
  return events;
});

/// The app's Dio. Only the rest backend uses it.
final httpClientProvider = Provider<Dio>((ref) {
  final events = ref.watch(unauthorizedEventsProvider);
  return createHttpClient(
    baseUrl: Env.apiBaseUrl,
    storage: ref.watch(secureStorageProvider),
    onUnauthorized: () => events.add(null),
  );
});
