import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/extensions/get_snack_ext.dart';
import '../../../core/extensions/string_ext.dart';
import '../../../core/utils/navigation.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../data/initiatives_repository.dart';
import '../models/initiative.dart';
import 'initiatives_list_controller.dart';

/// Create (no id) or edit (with id) an initiative.
class InitiativeFormController extends GetxController {
  InitiativeFormController(this._repo, {this.initiativeId});

  final InitiativesRepository _repo;

  /// From the route's `?id=` query parameter; null when creating.
  final String? initiativeId;

  bool get isEdit => initiativeId != null && initiativeId!.isNotEmpty;

  // Limits shared by validators and input formatters.
  static const titleMin = 3;
  static const titleMax = 120;
  static const descriptionMin = 20;
  static const descriptionMax = 2000;
  static const locationMax = 120;
  static const beneficiariesMax = 1000000;
  static const budgetMax = 100000000;

  final formKey = GlobalKey<FormState>();
  final endDateFieldKey = GlobalKey<FormFieldState<DateTime>>();
  final titleCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final beneficiariesCtrl = TextEditingController();
  final budgetCtrl = TextEditingController();

  final category = Rxn<InitiativeCategory>();
  final status = InitiativeStatus.draft.obs;
  final organizationId = RxnString();
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();

  final organizations = <OrganizationRef>[].obs;
  final organizationsLoading = false.obs;
  final organizationsError = RxnString();

  /// Edit mode: loading the initiative to edit.
  final isLoading = false.obs;
  final loadError = RxnString();
  final isSaving = false.obs;

  Initiative? _original;
  Map<String, Object?> _initialSnapshot = const {};

  /// New initiatives start as draft or active; completing or cancelling
  /// happens when editing an existing one.
  List<InitiativeStatus> get statusOptions => isEdit
      ? InitiativeStatus.values
      : const [InitiativeStatus.draft, InitiativeStatus.active];

  @override
  void onInit() {
    super.onInit();
    loadOrganizations();
    if (isEdit) {
      loadInitiative();
    } else {
      _initialSnapshot = _snapshot();
    }
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    descriptionCtrl.dispose();
    locationCtrl.dispose();
    beneficiariesCtrl.dispose();
    budgetCtrl.dispose();
    super.onClose();
  }

  Future<void> loadOrganizations() async {
    organizationsLoading.value = true;
    organizationsError.value = null;
    try {
      organizations.assignAll(await _repo.organizations());
    } on ApiException catch (e) {
      organizationsError.value = e.message;
    } finally {
      if (!isClosed) organizationsLoading.value = false;
    }
  }

  Future<void> loadInitiative() async {
    isLoading.value = true;
    loadError.value = null;
    try {
      _populate(await _repo.getById(initiativeId!));
    } on ApiException catch (e) {
      loadError.value = e.message;
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  void _populate(Initiative i) {
    _original = i;
    titleCtrl.text = i.title;
    descriptionCtrl.text = i.description;
    locationCtrl.text = i.locationName;
    beneficiariesCtrl.text = '${i.targetBeneficiaries}';
    budgetCtrl.text = _formatPlain(i.budget);
    category.value = i.category;
    status.value = i.status;
    organizationId.value = i.organizationId;
    startDate.value = i.startDate;
    endDate.value = i.endDate;
    _initialSnapshot = _snapshot();
  }

  static String _formatPlain(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  // ── Validation ───────────────────────────────────────────────────────────

  String? validateStartDate(DateTime? value) =>
      value == null ? 'validation_required'.tr : null;

  /// End date is optional but may not be before the start date
  /// (same day is allowed).
  String? validateEndDate(DateTime? value) {
    final start = startDate.value;
    if (value == null || start == null) return null;
    final s = DateTime(start.year, start.month, start.day);
    final e = DateTime(value.year, value.month, value.day);
    return e.isBefore(s) ? 'validation_end_before_start'.tr : null;
  }

  void setStartDate(DateTime? value) {
    startDate.value = value;
    // Re-check only the end date against the new start, so a conflict
    // shows immediately without flagging untouched fields.
    if (endDate.value != null) endDateFieldKey.currentState?.validate();
  }

  void setEndDate(DateTime? value) => endDate.value = value;

  // ── Saving ───────────────────────────────────────────────────────────────

  /// Builds the input from the form. Call only after validation passed.
  InitiativeInput buildInput() => InitiativeInput(
    title: titleCtrl.text.trim(),
    description: descriptionCtrl.text.trim(),
    category: category.value!,
    status: status.value,
    startDate: startDate.value!,
    endDate: endDate.value,
    locationName: locationCtrl.text.trim(),
    // No map picker yet: keep the stored coordinates unchanged.
    latitude: _original?.latitude,
    longitude: _original?.longitude,
    targetBeneficiaries: beneficiariesCtrl.text.toIntOrNull!,
    budget: budgetCtrl.text.toDoubleOrNull!,
    organizationId: organizationId.value!,
  );

  Future<void> save() async {
    if (isSaving.value) return; // Prevents double submission.
    if (!(formKey.currentState?.validate() ?? false)) {
      Get.failure('form_has_errors'.tr);
      return;
    }

    isSaving.value = true;
    try {
      final input = buildInput();
      final Initiative saved;
      if (isEdit) {
        saved = await _repo.update(initiativeId!, input);
      } else {
        saved = await _repo.create(input);
      }
      _initialSnapshot = _snapshot();
      if (Get.isRegistered<InitiativesListController>()) {
        Get.find<InitiativesListController>().refreshList();
      }
      if (isEdit) {
        backOr(Routes.initiativeDetailsFor(saved.id), result: true);
        Get.success('initiative_updated'.tr);
      } else {
        // Replace the form with the new initiative's page.
        Get.offNamed(Routes.initiativeDetailsFor(saved.id));
        Get.success('initiative_created'.tr);
      }
    } on ApiException catch (e) {
      Get.failure(e.message);
    } finally {
      if (!isClosed) isSaving.value = false;
    }
  }

  // ── Leaving ──────────────────────────────────────────────────────────────

  bool get isDirty => !_sameSnapshot(_snapshot(), _initialSnapshot);

  /// Asks before discarding unsaved changes; true when leaving is fine.
  Future<bool> confirmDiscard() async {
    if (!isDirty || isSaving.value) return !isSaving.value;
    return ConfirmDialog.show(
      title: 'discard_changes_title'.tr,
      message: 'discard_changes_message'.tr,
      confirmLabel: 'discard'.tr,
    );
  }

  Future<void> cancel() async {
    if (await confirmDiscard()) {
      backOr(
        isEdit
            ? Routes.initiativeDetailsFor(initiativeId!)
            : Routes.initiatives,
      );
    }
  }

  Map<String, Object?> _snapshot() => {
    'title': titleCtrl.text.trim(),
    'description': descriptionCtrl.text.trim(),
    'location': locationCtrl.text.trim(),
    'beneficiaries': beneficiariesCtrl.text.trim(),
    'budget': budgetCtrl.text.trim(),
    'category': category.value,
    'status': status.value,
    'organization': organizationId.value,
    'start': startDate.value,
    'end': endDate.value,
  };

  static bool _sameSnapshot(Map<String, Object?> a, Map<String, Object?> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }
}
