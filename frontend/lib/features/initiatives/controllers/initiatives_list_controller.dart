import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/paginated.dart';
import '../../../core/controllers/list_query.dart';
import '../../../core/controllers/paginated_list_controller.dart';
import '../../auth/controllers/auth_controller.dart';
import '../data/initiatives_repository.dart';
import '../models/initiative.dart';
import '../models/initiative_permissions.dart';

class InitiativesListController extends PaginatedListController<Initiative> {
  InitiativesListController(this._repo, this._auth);

  final InitiativesRepository _repo;
  final AuthController _auth;

  /// Loaded once for the organization filter; the filter is hidden if this
  /// fails (the list itself still works).
  final organizations = <OrganizationRef>[].obs;

  bool get canCreate => InitiativePermissions.canCreate(_auth.user.value);

  @override
  void onInit() {
    super.onInit();
    _loadOrganizations();
  }

  Future<void> _loadOrganizations() async {
    try {
      organizations.assignAll(await _repo.organizations());
    } catch (_) {
      // Optional filter: ignore.
    }
  }

  @override
  Future<Paginated<Initiative>> fetchPage(ListQuery query) => _repo.list(query);

  @override
  List<SortSpec> get sortSpecs => [
    SortSpec(field: InitiativeSort.createdAt, label: 'sort_newest'.tr),
    SortSpec(
      field: InitiativeSort.startDate,
      label: 'sort_start_date'.tr,
      defaultOrder: SortOrder.asc,
    ),
    SortSpec(
      field: InitiativeSort.title,
      label: 'sort_title'.tr,
      defaultOrder: SortOrder.asc,
    ),
  ];

  @override
  List<FilterSpec> get filterSpecs => [
    if (InitiativePermissions.canFilterByStatus(_auth.user.value))
      FilterSpec(
        key: InitiativeFilters.status,
        label: 'initiative_status'.tr,
        icon: Icons.flag_outlined,
        options: [
          for (final s in InitiativeStatus.values)
            FilterOption(s.apiValue, s.labelKey.tr),
        ],
      ),
    FilterSpec(
      key: InitiativeFilters.category,
      label: 'initiative_category'.tr,
      icon: Icons.category_outlined,
      options: [
        for (final c in InitiativeCategory.values)
          FilterOption(c.apiValue, c.labelKey.tr),
      ],
    ),
    if (organizations.isNotEmpty)
      FilterSpec(
        key: InitiativeFilters.organizationId,
        label: 'initiative_organization'.tr,
        icon: Icons.apartment_outlined,
        options: [for (final o in organizations) FilterOption(o.id, o.name)],
      ),
  ];

  void openDetails(Initiative initiative) =>
      Get.toNamed(Routes.initiativeDetailsFor(initiative.id));

  void openCreate() => Get.toNamed(Routes.initiativeForm);
}
