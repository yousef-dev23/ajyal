import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// A readable error produced from any failure in the data layer.
///
/// The backend error envelope is:
/// `{ "success": false, "statusCode": 400, "message": "...", "errors": [...] }`
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.errors = const []});

  /// Already translated, ready to show to the user.
  final String message;
  final int? statusCode;

  /// Field-level validation messages from the server, if any.
  final List<String> errors;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;

  /// True when the server was never reached (offline, DNS, timeout).
  bool get isNetwork => statusCode == null;

  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) return _fromDio(error);
    return ApiException('something_went_wrong'.tr);
  }

  static ApiException _fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.transformTimeout:
        return ApiException('server_waking_up'.tr);
      case DioExceptionType.connectionError:
        return ApiException('error_no_connection'.tr);
      case DioExceptionType.cancel:
        return ApiException('request_cancelled'.tr);
      case DioExceptionType.badCertificate:
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }

    final status = e.response?.statusCode;
    final data = e.response?.data;
    final errors = <String>[];
    String? serverMessage;

    if (data is Map) {
      final rawErrors = data['errors'];
      if (rawErrors is List) {
        errors.addAll(rawErrors.map((x) => x.toString()));
      }
      final rawMessage = data['message'];
      if (rawMessage is List) {
        // NestJS default ValidationPipe returns message as a list.
        errors.addAll(rawMessage.map((x) => x.toString()));
      } else if (rawMessage != null) {
        serverMessage = rawMessage.toString();
      }
    }

    final message = errors.isNotEmpty
        ? errors.join('\n')
        : serverMessage ?? _fallbackFor(status);
    return ApiException(message, statusCode: status, errors: errors);
  }

  static String _fallbackFor(int? status) => switch (status) {
    null => 'error_no_connection'.tr,
    401 => 'error_unauthorized'.tr,
    403 => 'error_forbidden'.tr,
    404 => 'error_not_found'.tr,
    409 => 'error_conflict'.tr,
    >= 500 => 'error_server'.tr,
    _ => 'something_went_wrong'.tr,
  };

  @override
  String toString() => message;
}
