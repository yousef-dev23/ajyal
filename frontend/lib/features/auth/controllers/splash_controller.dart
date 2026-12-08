import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import 'auth_controller.dart';

/// Restores the session on cold start / web refresh before any protected
/// page is shown.
class SplashController extends GetxController {
  SplashController(this._auth);
  final AuthController _auth;

  final isOffline = false.obs;

  @override
  void onReady() {
    super.onReady();
    restore();
  }

  Future<void> restore() async {
    isOffline.value = false;
    final result = await _auth.restoreSession();
    switch (result) {
      case RestoreResult.authenticated:
        Get.offAllNamed(_auth.takePendingRoute());
      case RestoreResult.unauthenticated:
        // Keep the pending route: login reopens it after sign-in.
        Get.offAllNamed(Routes.login);
      case RestoreResult.offline:
        isOffline.value = true;
    }
  }

  Future<void> signInAgain() => _auth.logout();
}
