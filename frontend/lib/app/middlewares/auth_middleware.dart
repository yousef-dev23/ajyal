import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../features/auth/controllers/auth_controller.dart';
import '../routes/app_routes.dart';

/// Protects every signed-in route.
///
/// - authenticated → continue;
/// - token stored but user not restored yet (cold start, web refresh)
///   → splash, which validates the token and then reopens this route;
/// - no token → login, which reopens this route after sign-in.
///
/// Splash and login never carry this middleware, so no redirect loop.
class AuthMiddleware extends GetMiddleware {
  AuthMiddleware() : super(priority: 0);

  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (auth.isAuthenticated) return null;
    auth.rememberPendingRoute(route);
    return RouteSettings(name: auth.hasToken ? Routes.splash : Routes.login);
  }
}
