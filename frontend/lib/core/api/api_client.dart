import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' show GetxService;

import '../../app/config/app_config.dart';
import '../storage/session_storage.dart';

/// The single Dio instance used by every repository.
///
/// - attaches `Authorization: Bearer <token>` when a session exists;
/// - reports `401` responses through [onUnauthorized] so the auth layer can
///   end the session (the client itself knows nothing about navigation);
/// - unwraps the `{ success, message, data }` envelope via [unwrap].
class ApiClient extends GetxService {
  ApiClient(this._session, {Dio? dio}) : dio = dio ?? Dio();

  final SessionStorage _session;
  final Dio dio;

  /// Set by the auth layer. Called once per 401 on an authenticated request.
  void Function()? onUnauthorized;

  /// Requests that must never trigger [onUnauthorized] (a wrong password on
  /// login is a 401 too, but it is not an expired session).
  static const _authFreePaths = ['/auth/login', '/auth/register'];

  @override
  void onInit() {
    super.onInit();
    dio.options = BaseOptions(
      baseUrl: AppConfig.apiUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: const {'Accept': 'application/json'},
    );
    dio.interceptors.add(
      InterceptorsWrapper(onRequest: _attachToken, onError: _handleError),
    );
    if (kDebugMode) {
      // Bodies and headers are not logged: they carry passwords and tokens.
      dio.interceptors.add(
        LogInterceptor(requestHeader: false, responseHeader: false),
      );
    }
  }

  void _attachToken(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _session.token;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  void _handleError(DioException e, ErrorInterceptorHandler handler) {
    final isAuthFree = _authFreePaths.any(e.requestOptions.path.endsWith);
    final hadToken = e.requestOptions.headers.containsKey('Authorization');
    if (e.response?.statusCode == 401 && hadToken && !isAuthFree) {
      onUnauthorized?.call();
    }
    handler.next(e);
  }

  /// Returns the `data` field of the standard envelope, or the raw body when
  /// the response is not wrapped.
  static dynamic unwrap(Response<dynamic> response) {
    final body = response.data;
    if (body is Map && body.containsKey('data')) return body['data'];
    return body;
  }

  /// Removes empty query values so `?search=&status=` is never sent.
  static Map<String, dynamic> cleanQuery(Map<String, dynamic> query) => {
    for (final e in query.entries)
      if (e.value != null && '${e.value}'.isNotEmpty) e.key: e.value,
  };
}
