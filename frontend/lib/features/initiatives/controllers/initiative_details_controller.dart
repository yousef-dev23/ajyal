import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/extensions/get_snack_ext.dart';
import '../../../core/utils/navigation.dart';
import '../../auth/controllers/auth_controller.dart';
import '../data/initiatives_repository.dart';
import '../models/initiative.dart';
import '../models/initiative_permissions.dart';
import 'initiatives_list_controller.dart';

class InitiativeDetailsController extends GetxController {
  InitiativeDetailsController(this._repo, this._auth, this.initiativeId);

  final InitiativesRepository _repo;
  final AuthController _auth;

  /// From the route's `?id=` query parameter.
  final String? initiativeId;

  final initiative = Rxn<Initiative>();
  final isLoading = false.obs;
  final error = RxnString();
  final notFound = false.obs;
  final isDeleting = false.obs;

  bool get canEdit {
    final i = initiative.value;
    return i != null && InitiativePermissions.canEdit(_auth.user.value, i);
  }

  bool get canDelete => InitiativePermissions.canDelete(_auth.user.value);

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final id = initiativeId;
    if (id == null || id.isEmpty) {
      notFound.value = true;
      return;
    }
    isLoading.value = true;
    error.value = null;
    notFound.value = false;
    try {
      initiative.value = await _repo.getById(id);
    } on ApiException catch (e) {
      if (e.isNotFound) {
        notFound.value = true;
      } else {
        error.value = e.message;
      }
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  Future<void> openEdit() async {
    final id = initiative.value?.id;
    if (id == null) return;
    final saved = await Get.toNamed(Routes.initiativeEditFor(id));
    if (saved == true && !isClosed) await load();
  }

  /// Deletes after the view has confirmed with the user.
  Future<void> delete() async {
    final id = initiative.value?.id;
    if (id == null || isDeleting.value) return;
    isDeleting.value = true;
    try {
      await _repo.delete(id);
      if (Get.isRegistered<InitiativesListController>()) {
        Get.find<InitiativesListController>().refreshList();
      }
      backOr(Routes.initiatives, result: true);
      Get.success('initiative_deleted'.tr);
    } on ApiException catch (e) {
      Get.failure(e.message);
    } finally {
      if (!isClosed) isDeleting.value = false;
    }
  }

  void backToList() => backOr(Routes.initiatives);
}
