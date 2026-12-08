import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One fake answer: a status and a JSON body (null = empty body).
typedef FakeReply = ({int status, Object? body});

/// Replaces the network in tests. [handler] gets each request and returns
/// the answer (or throws, for example DioException.connectionError).
/// [requests] keeps every request, so a test can check paths and headers.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  final FakeReply Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = handler(options);
    return ResponseBody.fromString(
      reply.body == null ? '' : jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
