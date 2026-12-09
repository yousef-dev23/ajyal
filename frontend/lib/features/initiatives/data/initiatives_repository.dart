import '../../../core/api/paginated.dart';
import '../../../core/controllers/list_query.dart';
import '../models/initiative.dart';

/// Filter keys understood by [InitiativesRepository.list].
abstract final class InitiativeFilters {
  static const status = 'status';
  static const category = 'category';
  static const organizationId = 'organizationId';
}

/// Sort fields understood by [InitiativesRepository.list].
abstract final class InitiativeSort {
  static const createdAt = 'createdAt';
  static const startDate = 'startDate';
  static const title = 'title';
}

/// Data access for initiatives. Controllers depend on this interface only.
///
/// Today it is implemented by [MockInitiativesRepository]; an API-backed
/// implementation replaces it in the initiatives binding once the backend
/// contract is confirmed, with no change to controllers or views.
///
/// Every method throws `ApiException` on failure.
abstract interface class InitiativesRepository {
  /// One page, searched/filtered/sorted per [query].
  /// Filters use the keys in [InitiativeFilters] with enum `apiValue`s.
  Future<Paginated<Initiative>> list(ListQuery query);

  Future<Initiative> getById(String id);

  Future<Initiative> create(InitiativeInput input);

  Future<Initiative> update(String id, InitiativeInput input);

  Future<void> delete(String id);

  /// Organizations an initiative can belong to (form dropdown and filter).
  Future<List<OrganizationRef>> organizations();
}
