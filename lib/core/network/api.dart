import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../error/failure.dart';
import '../storage/secure_store.dart';
import '../utils/json.dart';

/// All requests to the backend go through here.
///
/// It adds the access token, refreshes it once when it expires (requests that
/// run at the same time wait for that one refresh), and turns every problem
/// into a [Failure].
class Api {
  Api({required String baseUrl, required this._store, Dio? dio})
    : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 8)
      ..sendTimeout = const Duration(seconds: 60)
      ..receiveTimeout = const Duration(seconds: 15)
      ..validateStatus = ((_) => true);
  }

  final Dio _dio;
  final SecureStore _store;

  final _expired = StreamController<void>.broadcast();

  /// Fires when the refresh token is not accepted any more.
  Stream<void> get onSessionExpired => _expired.stream;

  final _restored = StreamController<void>.broadcast();
  bool _wasOffline = false;

  /// Fires at the first answer after a request that found no connection.
  Stream<void> get onRestored => _restored.stream;

  Future<void>? _refreshing;

  Future<Json> get(String path, {Map<String, dynamic>? query}) =>
      _json('GET', path, query: query);

  Future<Json> post(String path, [Object? body]) => _json('POST', path, body: () => body);

  Future<Json> put(String path, Object body) => _json('PUT', path, body: () => body);

  Future<Json> patch(String path) => _json('PATCH', path);

  Future<Json> delete(String path) => _json('DELETE', path);

  /// [form] builds the body, because a form can be sent only once and a
  /// request may be repeated after a token refresh.
  Future<Json> upload(String path, FutureOr<FormData> Function() form) =>
      _json('POST', path, body: form);

  /// For login and refresh: no token is sent and a 401 is the final answer.
  Future<Json> postPublic(String path, Object body) =>
      _json('POST', path, body: () => body, isPublic: true);

  Future<Uint8List> bytes(String path) async {
    final response = await _send('GET', path, responseType: ResponseType.bytes);
    return Uint8List.fromList(response.data as List<int>);
  }

  Future<Json> _json(
    String method,
    String path, {
    Map<String, dynamic>? query,
    FutureOr<Object?> Function()? body,
    bool isPublic = false,
  }) async {
    final response = await _send(method, path, query: query, body: body, isPublic: isPublic);
    final data = response.data;
    if (data is Map) return Json.from(data);
    throw Failure(FailureKind.server, status: response.statusCode);
  }

  Future<Response<dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    FutureOr<Object?> Function()? body,
    bool isPublic = false,
    ResponseType responseType = ResponseType.json,
  }) async {
    Future<Response<dynamic>> attempt(String? token) async {
      try {
        final response = await _dio.request<dynamic>(
          path,
          data: await body?.call(),
          queryParameters: query,
          options: Options(
            method: method,
            responseType: responseType,
            headers: {if (token != null) 'Authorization': 'Bearer $token'},
          ),
        );
        // Never log bodies: they hold passwords and personal data.
        if (kDebugMode) debugPrint('[API] $method $path -> ${response.statusCode}');
        if (_wasOffline) {
          _wasOffline = false;
          _restored.add(null);
        }
        return response;
      } on DioException catch (error) {
        if (kDebugMode) debugPrint('[API] $method $path -> ${error.type.name}');
        _wasOffline = true;
        throw const Failure(FailureKind.offline);
      }
    }

    final token = isPublic ? null : _store.accessToken;
    var response = await attempt(token);
    if (response.statusCode == 401 && !isPublic) {
      await _refresh(token);
      response = await attempt(_store.accessToken);
    }
    if ((response.statusCode ?? 500) >= 400) throw _failure(response, isPublic: isPublic);
    return response;
  }

  /// [used] is the token that was refused. If another request already replaced
  /// it, there is nothing to do.
  Future<void> _refresh(String? used) {
    if (_refreshing == null && _store.accessToken != null && _store.accessToken != used) {
      return Future.value();
    }
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  Future<void> _doRefresh() async {
    final token = _store.refreshToken;
    if (token != null) {
      try {
        final answer = await postPublic('/api/auth/refresh', {'refresh_token': token});
        await _store.saveTokens(answer.str('access_token'), answer.str('refresh_token'));
        return;
      } on Failure catch (failure) {
        // Only a clear "no" ends the login. A bad connection must not.
        if (failure.status != 401 && failure.status != 400) rethrow;
      }
    }
    await _store.clearTokens();
    _expired.add(null);
    throw const Failure(FailureKind.session, status: 401, code: 'session_expired');
  }

  Failure _failure(Response<dynamic> response, {required bool isPublic}) {
    final status = response.statusCode ?? 500;
    final data = response.data is Map ? Json.from(response.data as Map) : <String, dynamic>{};
    return Failure(
      switch (status) {
        401 when !isPublic => FailureKind.session,
        404 => FailureKind.notFound,
        >= 500 => FailureKind.server,
        _ => FailureKind.rejected,
      },
      message: data.strOrNull('message'),
      code: data.strOrNull('code'),
      status: status,
      data: data,
    );
  }
}
