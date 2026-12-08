import 'package:get/get.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../models/user_preferences.dart';

/// `/preferences` endpoints: get (creates defaults if none), save, reset.
class PreferencesRepository {
  PreferencesRepository(this._api);
  final ApiClient _api;

  Future<UserPreferences> fetch() async {
    try {
      final res = await _api.dio.get<dynamic>('/preferences');
      return _parse(ApiClient.unwrap(res));
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<UserPreferences> save(UserPreferences prefs) async {
    try {
      final res = await _api.dio.put<dynamic>(
        '/preferences',
        data: prefs.toJson(),
      );
      final data = ApiClient.unwrap(res);
      return data is Map ? _parse(data) : prefs;
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> reset() async {
    try {
      await _api.dio.delete<dynamic>('/preferences');
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  UserPreferences _parse(Object? data) {
    if (data is! Map) throw ApiException('error_unexpected_response'.tr);
    return UserPreferences.fromJson(Map<String, dynamic>.from(data));
  }
}
