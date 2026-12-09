import 'package:get/get.dart';

import '../../auth/controllers/auth_controller.dart';
import '../controllers/initiative_details_controller.dart';
import '../controllers/initiative_form_controller.dart';
import '../controllers/initiatives_list_controller.dart';
import '../data/initiatives_repository.dart';
import '../data/mock_initiatives_repository.dart';

/// Registers the initiatives data source once for the session.
///
/// This is the single place to switch from the mock to an API-backed
/// repository when the backend contract is confirmed. Tests register their
/// own [InitiativesRepository] first, which this respects.
void ensureInitiativesRepository() {
  if (Get.isRegistered<InitiativesRepository>()) return;
  Get.put<InitiativesRepository>(
    MockInitiativesRepository(
      currentUser: () => Get.find<AuthController>().user.value,
    ),
    permanent: true,
  );
}

/// The route's `?id=` value, read while the route is being built.
String? _routeId() {
  final id = Get.parameters['id'];
  return (id == null || id.isEmpty) ? null : id;
}

class InitiativesListBinding extends Bindings {
  @override
  void dependencies() {
    ensureInitiativesRepository();
    Get.lazyPut(() => InitiativesListController(Get.find(), Get.find()));
  }
}

class InitiativeDetailsBinding extends Bindings {
  @override
  void dependencies() {
    ensureInitiativesRepository();
    final id = _routeId();
    Get.lazyPut(() => InitiativeDetailsController(Get.find(), Get.find(), id));
  }
}

class InitiativeFormBinding extends Bindings {
  @override
  void dependencies() {
    ensureInitiativesRepository();
    final id = _routeId();
    Get.lazyPut(() => InitiativeFormController(Get.find(), initiativeId: id));
  }
}
