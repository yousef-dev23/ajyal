import 'package:get/get.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/auth_session.dart';
import '../models/user.dart';

/// Auth endpoints: login, register and current user.
class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  /// `POST /auth/login` → `{ accessToken, user }`
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _api.dio.post<dynamic>(
        '/auth/login',
        data: {'email': email.trim(), 'password': password},
      );
      final session = AuthSession.tryParse(ApiClient.unwrap(res));
      if (session == null) throw ApiException('error_unexpected_response'.tr);
      return session;
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `POST /auth/register`. Returns a session when the backend signs the new
  /// volunteer in directly, or null when they must sign in afterwards.
  Future<AuthSession?> register(RegisterRequest request) async {
    try {
      final res = await _api.dio.post<dynamic>(
        '/auth/register',
        data: request.toJson(),
      );
      return AuthSession.tryParse(ApiClient.unwrap(res));
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  /// `GET /auth/me` → current user from the token.
  Future<User> me() async {
    try {
      final res = await _api.dio.get<dynamic>('/auth/me');
      final data = ApiClient.unwrap(res);
      if (data is! Map) throw ApiException('error_unexpected_response'.tr);
      return User.fromJson(Map<String, dynamic>.from(data));
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
