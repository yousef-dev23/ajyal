import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/models/user_role.dart';
import '../../features/auth/controllers/auth_controller.dart';

/// Shows [child] only to the given roles.
///
/// UX only: hiding a button is not security. The server rejects
/// forbidden requests with 403.
class RoleVisible extends StatelessWidget {
  const RoleVisible({
    super.key,
    required this.roles,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  final List<UserRole> roles;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Obx(() => auth.hasAnyRole(roles) ? child : fallback);
  }
}
