import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/models/user_role.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../routes/app_routes.dart';

/// Sends users whose role may not open a route back to the dashboard.
///
/// This is UX only: the server rejects forbidden requests with 403.
/// Runs after [AuthMiddleware]; the dashboard is open to every role,
/// so the redirect cannot loop.
class RoleMiddleware extends GetMiddleware {
  RoleMiddleware(this.allowed) : super(priority: 1);

  final List<UserRole> allowed;

  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (!auth.isAuthenticated) return null; // AuthMiddleware handles it.
    return auth.hasAnyRole(allowed)
        ? null
        : const RouteSettings(name: Routes.dashboard);
  }
}
