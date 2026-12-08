import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/extensions/get_snack_ext.dart';
import '../../../core/models/user_role.dart';
import '../../../core/storage/session_storage.dart';
import '../../settings/controllers/settings_controller.dart';
import '../data/auth_repository.dart';
import '../models/auth_session.dart';
import '../models/user.dart';

enum RestoreResult { authenticated, unauthenticated, offline }

/// Owns the session for the whole app lifetime (registered as permanent).
///
/// Session states:
/// - no token → signed out;
/// - token but [user] not loaded yet → restoring (handled by the splash page);
/// - token and [user] → authenticated.
class AuthController extends GetxController {
  AuthController(this._repo, this._session, this._api);

  final AuthRepository _repo;
  final SessionStorage _session;
  final ApiClient _api;

  final user = Rxn<User>();

  /// The protected route the user tried to open before being redirected
  /// to the splash or login page; reopened after sign-in.
  String? _pendingRoute;

  bool _handlingExpiry = false;

  bool get hasToken => _session.hasToken;
  bool get isAuthenticated => hasToken && user.value != null;
  UserRole? get role => user.value?.role;

  bool hasAnyRole(Iterable<UserRole> roles) =>
      role != null && roles.contains(role);

  @override
  void onInit() {
    super.onInit();
    _api.onUnauthorized = _onSessionExpired;
  }

  void rememberPendingRoute(String? route) {
    if (route == null || _isPublic(route)) return;
    _pendingRoute = route;
  }

  String takePendingRoute() {
    final route = _pendingRoute ?? Routes.dashboard;
    _pendingRoute = null;
    return route;
  }

  static bool _isPublic(String route) =>
      route == Routes.splash ||
      route.startsWith(Routes.login) ||
      route.startsWith(Routes.register);

  /// Validates the stored token with `GET /auth/me`.
  Future<RestoreResult> restoreSession() async {
    if (!hasToken) return RestoreResult.unauthenticated;
    try {
      final me = await _repo.me();
      user.value = me;
      await _applyServerPreferences();
      return RestoreResult.authenticated;
    } on ApiException catch (e) {
      if (e.isUnauthorized || e.isForbidden) {
        await _clearLocalSession();
        return RestoreResult.unauthenticated;
      }
      return RestoreResult.offline;
    }
  }

  Future<void> login({required String email, required String password}) async {
    final session = await _repo.login(email: email, password: password);
    await _startSession(session);
  }

  /// Returns true when the backend signed the new volunteer in directly.
  Future<bool> register(RegisterRequest request) async {
    final session = await _repo.register(request);
    if (session == null) return false;
    await _startSession(session);
    return true;
  }

  Future<void> logout() async {
    await _clearLocalSession();
    _pendingRoute = null;
    Get.offAllNamed(Routes.login);
  }

  Future<void> _startSession(AuthSession session) async {
    await _session.saveToken(session.accessToken);
    user.value = session.user;
    await _applyServerPreferences();
    Get.offAllNamed(takePendingRoute());
  }

  Future<void> _clearLocalSession() async {
    user.value = null;
    await _session.clearSession();
  }

  Future<void> _applyServerPreferences() async {
    if (Get.isRegistered<SettingsController>()) {
      await Get.find<SettingsController>().loadFromServer();
    }
  }

  /// Called by [ApiClient] on a 401 for a request that carried a token.
  Future<void> _onSessionExpired() async {
    if (!isAuthenticated) {
      // Restoring or already signed out: the caller handles navigation.
      await _session.clearSession();
      return;
    }
    if (_handlingExpiry) return;
    _handlingExpiry = true;
    try {
      rememberPendingRoute(Get.currentRoute);
      await _clearLocalSession();
      Get.offAllNamed(Routes.login);
      Get.info('session_expired'.tr);
    } finally {
      _handlingExpiry = false;
    }
  }
}
