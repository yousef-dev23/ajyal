import 'package:ajyal/app/bindings/initial_binding.dart';
import 'package:ajyal/core/models/user_role.dart';
import 'package:ajyal/core/storage/session_storage.dart';
import 'package:ajyal/features/auth/controllers/auth_controller.dart';
import 'package:ajyal/features/auth/models/user.dart';
import 'package:get/get.dart';

/// Registers the real app services over in-memory storage.
///
/// [role] given → a signed-in user with a token;
/// [tokenOnly] → a stored token whose user has not been restored yet.
AuthController setUpApp({
  UserRole? role,
  bool tokenOnly = false,
  String lang = 'en',
}) {
  Get.reset();
  Get.testMode = true;
  final store = MemoryStore()..write('lang', lang);
  if (role != null || tokenOnly) store.write('token', 'test-token');
  InitialBinding(store: store).dependencies();

  final auth = Get.find<AuthController>();
  if (role != null) {
    auth.user.value = User(
      id: 'u1',
      name: 'Test ${role.name}',
      email: '${role.name}@ajyal.ps',
      role: role,
    );
  }
  return auth;
}
