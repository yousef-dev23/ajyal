import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../features/auth/controllers/auth_controller.dart';
import '../routes/app_routes.dart';

/// For the login and register pages: a signed-in user goes to the dashboard,
/// and a stored but unverified token goes to the splash to be restored.
class GuestMiddleware extends GetMiddleware {
  GuestMiddleware() : super(priority: 0);

  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (auth.isAuthenticated) {
      return const RouteSettings(name: Routes.dashboard);
    }
    if (auth.hasToken) return const RouteSettings(name: Routes.splash);
    return null;
  }
}
