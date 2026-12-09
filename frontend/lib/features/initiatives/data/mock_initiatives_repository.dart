import 'package:get/get.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/api/paginated.dart';
import '../../../core/controllers/list_query.dart';
import '../../../core/models/user_role.dart';
import '../../auth/models/user.dart';
import '../models/initiative.dart';
import 'initiatives_repository.dart';
import 'mock_initiatives_seed.dart';

/// In-memory [InitiativesRepository] for development until the backend
/// contract is confirmed. It imitates the behaviour the screens rely on:
/// search, filters, sorting with a stable tie-breaker, pagination,
/// create/update/delete, and "volunteers only see active initiatives".
///
/// Data lives for the app session only. Nothing here describes the real
/// API; it is isolated so the binding can swap in an API repository.
class MockInitiativesRepository implements InitiativesRepository {
  MockInitiativesRepository({
    required this._currentUser,
    List<Initiative>? seed,
    List<OrganizationRef>? organizations,
    this.latency = const Duration(milliseconds: 350),
    DateTime Function()? clock,
  }) : _items = [...(seed ?? MockInitiativesSeed.initiatives())],
       _organizations = organizations ?? MockInitiativesSeed.organizations,
       _clock = clock ?? DateTime.now;

  final User? Function() _currentUser;
  final List<Initiative> _items;
  final List<OrganizationRef> _organizations;
  final DateTime Function() _clock;

  /// Simulated network delay, so loading states are visible in development.
  final Duration latency;

  int _nextId = 1;

  Future<void> _delay() =>
      latency == Duration.zero ? Future.value() : Future.delayed(latency);

  bool get _isVolunteer => _currentUser()?.role == UserRole.volunteer;

  bool _visible(Initiative i) =>
      !_isVolunteer || i.status == InitiativeStatus.active;

  @override
  Future<Paginated<Initiative>> list(ListQuery query) async {
    await _delay();
    final search = query.search.toLowerCase();
    final status = query.filter(InitiativeFilters.status);
    final category = query.filter(InitiativeFilters.category);
    final orgId = query.filter(InitiativeFilters.organizationId);

    final matches = _items.where((i) {
      if (!_visible(i)) return false;
      if (status != null && i.status.apiValue != status) return false;
      if (category != null && i.category.apiValue != category) return false;
      if (orgId != null && i.organizationId != orgId) return false;
      if (search.isNotEmpty) {
        final haystack =
            '${i.title} ${i.description} ${i.locationName} '
                    '${i.organization?.name ?? ''}'
                .toLowerCase();
        if (!haystack.contains(search)) return false;
      }
      return true;
    }).toList();

    matches.sort((a, b) {
      final primary = _compare(a, b, query.sortBy);
      final ordered = query.order == SortOrder.asc ? primary : -primary;
      // Stable tie-breaker so pages never overlap or skip items.
      return ordered != 0 ? ordered : a.id.compareTo(b.id);
    });

    final limit = query.limit < 1 ? 10 : query.limit;
    final total = matches.length;
    final totalPages = total == 0 ? 1 : (total / limit).ceil();
    final start = (query.page - 1) * limit;
    final pageItems = start >= total || start < 0
        ? <Initiative>[]
        : matches.sublist(start, (start + limit).clamp(0, total));

    return Paginated(
      items: pageItems,
      page: query.page,
      limit: limit,
      total: total,
      totalPages: totalPages,
    );
  }

  int _compare(Initiative a, Initiative b, String field) => switch (field) {
    InitiativeSort.title => a.title.toLowerCase().compareTo(
      b.title.toLowerCase(),
    ),
    InitiativeSort.startDate => a.startDate.compareTo(b.startDate),
    _ => (a.createdAt ?? DateTime(1970)).compareTo(
      b.createdAt ?? DateTime(1970),
    ),
  };

  @override
  Future<Initiative> getById(String id) async {
    await _delay();
    final found = _items.firstWhereOrNull((i) => i.id == id);
    if (found == null || !_visible(found)) throw _notFound();
    return found;
  }

  @override
  Future<Initiative> create(InitiativeInput input) async {
    await _delay();
    _requireStaff();
    final now = _clock();
    final user = _currentUser();
    final created = Initiative(
      id: 'mock-${_nextId++}',
      title: input.title,
      description: input.description,
      category: input.category,
      status: input.status,
      startDate: input.startDate,
      endDate: input.endDate,
      locationName: input.locationName,
      latitude: input.latitude,
      longitude: input.longitude,
      targetBeneficiaries: input.targetBeneficiaries,
      budget: input.budget,
      organizationId: input.organizationId,
      organization: _organizationFor(input.organizationId),
      // The creating coordinator owns the initiative.
      coordinatorId: user?.id,
      coordinatorName: user?.name,
      eventsCount: 0,
      assignmentsCount: 0,
      createdAt: now,
      updatedAt: now,
    );
    _items.add(created);
    return created;
  }

  @override
  Future<Initiative> update(String id, InitiativeInput input) async {
    await _delay();
    _requireStaff();
    final index = _items.indexWhere((i) => i.id == id);
    if (index < 0) throw _notFound();
    final user = _currentUser();
    if (user?.role == UserRole.coordinator &&
        _items[index].coordinatorId != user?.id) {
      throw _forbidden();
    }
    final updated = _items[index].copyWith(
      input: input,
      organization: _organizationFor(input.organizationId),
      updatedAt: _clock(),
    );
    _items[index] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    await _delay();
    if (_currentUser()?.role != UserRole.admin) throw _forbidden();
    final removed = _items.indexWhere((i) => i.id == id);
    if (removed < 0) throw _notFound();
    _items.removeAt(removed);
  }

  @override
  Future<List<OrganizationRef>> organizations() async {
    await _delay();
    return List.unmodifiable(_organizations);
  }

  OrganizationRef? _organizationFor(String id) =>
      _organizations.firstWhereOrNull((o) => o.id == id);

  void _requireStaff() {
    if (!(_currentUser()?.role.isStaff ?? false)) throw _forbidden();
  }

  ApiException _notFound() =>
      ApiException('error_not_found'.tr, statusCode: 404);

  ApiException _forbidden() =>
      ApiException('error_forbidden'.tr, statusCode: 403);
}
