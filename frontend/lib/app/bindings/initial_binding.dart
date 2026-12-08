import 'package:get/get.dart';

import '../../core/api/api_client.dart';
import '../../core/storage/session_storage.dart';
import '../../features/auth/controllers/auth_controller.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/settings/controllers/settings_controller.dart';
import '../../features/settings/data/preferences_repository.dart';

/// App-wide services, registered once and kept for the app's lifetime (IoC).
/// Feature bindings resolve these with `Get.find()`.
class InitialBinding extends Bindings {
  InitialBinding({this.store});

  /// Storage override for tests; defaults to GetStorage.
  final KeyValueStore? store;

  @override
  void dependencies() {
    final session = Get.put(
      SessionStorage(store ?? GetStorageStore()),
      permanent: true,
    );
    final api = Get.put(ApiClient(session), permanent: true);

    Get.put(
      SettingsController(PreferencesRepository(api), session),
      permanent: true,
    );
    Get.put(AuthController(AuthRepository(api), session, api), permanent: true);
  }
}
