import 'package:get/get.dart';

import '../../app/config/app_config.dart';
import '../api/api_exception.dart';
import '../api/paginated.dart';
import 'list_query.dart';

/// Base controller for every list screen: search, filters, sort and paging.
///
/// A feature controller implements [fetchPage] and, optionally, describes its
/// [filterSpecs] and [sortSpecs] so the shared list widgets can render the
/// controls. Guarantees:
///
/// - search is debounced, and search/filter/sort/page-size changes return
///   to page 1;
/// - a request identical to the one in flight is not sent twice;
/// - a slower, outdated response never overwrites a newer one;
/// - workers are disposed with the controller.
abstract class PaginatedListController<T> extends GetxController {
  static const searchDebounce = Duration(milliseconds: 400);
  static const pageSizeOptions = [10, 20, 50];

  final items = <T>[].obs;
  final isLoading = false.obs;
  final error = RxnString();

  /// True once the first request has finished (successfully or not).
  final hasLoaded = false.obs;

  final page = 1.obs;
  final totalPages = 1.obs;
  final total = 0.obs;
  late final pageSize = AppConfig.defaultPageSize.obs;

  final search = ''.obs;
  late final sortBy = defaultSortBy.obs;
  late final order = defaultOrder.obs;
  final filters = <String, String>{}.obs;

  Worker? _searchWorker;
  int _requestId = 0;
  ListQuery? _inFlight;
  ListQuery? _lastCompleted;

  /// Loads one page. Implementations only translate [query] for their
  /// repository; errors are handled here.
  Future<Paginated<T>> fetchPage(ListQuery query);

  /// Filter controls shown by the list toolbar. May depend on observables
  /// (it is read inside `Obx`).
  List<FilterSpec> get filterSpecs => const [];

  /// Sort choices shown by the list toolbar. The first is the default.
  List<SortSpec> get sortSpecs => const [];

  String get defaultSortBy =>
      sortSpecs.isEmpty ? 'createdAt' : sortSpecs.first.field;
  SortOrder get defaultOrder =>
      sortSpecs.isEmpty ? SortOrder.desc : sortSpecs.first.defaultOrder;

  ListQuery get currentQuery => ListQuery(
    page: page.value,
    limit: pageSize.value,
    search: search.value.trim(),
    sortBy: sortBy.value,
    order: order.value,
    filters: Map.unmodifiable(filters),
  );

  bool get isEmpty => hasLoaded.value && error.value == null && items.isEmpty;
  bool get hasActiveQuery =>
      search.value.trim().isNotEmpty || filters.isNotEmpty;
  int get activeFilterCount => filters.length;
  bool get hasPrevious => page.value > 1;
  bool get hasNext => page.value < totalPages.value;

  @override
  void onInit() {
    super.onInit();
    _searchWorker = debounce<String>(
      search,
      _onSearchSettled,
      time: searchDebounce,
    );
    load();
  }

  @override
  void onClose() {
    _searchWorker?.dispose();
    _requestId++; // Late responses after disposal are ignored.
    super.onClose();
  }

  void _onSearchSettled(String value) {
    // Skip when the effective search did not change (e.g. a trailing space,
    // or the field was cleared by clearFilters which already reloaded).
    final settled = value.trim();
    final reference = (_inFlight ?? _lastCompleted)?.search;
    if (settled == reference) return;
    goTo(1);
  }

  /// Fetches [currentQuery]. Pass [force] to re-send an identical request
  /// (pull-to-refresh, retry).
  Future<void> load({bool force = false}) async {
    final query = currentQuery;
    if (!force && isLoading.value && query == _inFlight) return;

    final requestId = ++_requestId;
    _inFlight = query;
    isLoading.value = true;
    error.value = null;
    try {
      final result = await fetchPage(query);
      if (requestId != _requestId) return;
      _lastCompleted = query;
      items.assignAll(result.items);
      totalPages.value = result.totalPages;
      total.value = result.total;
      // The page may no longer exist (e.g. after a delete): go to the last.
      if (result.items.isEmpty && page.value > result.totalPages) {
        page.value = result.totalPages;
        _inFlight = null;
        await load();
        return;
      }
    } catch (e) {
      if (requestId != _requestId) return;
      error.value = ApiException.from(e).message;
    } finally {
      if (requestId == _requestId) {
        _inFlight = null;
        isLoading.value = false;
        hasLoaded.value = true;
      }
    }
  }

  Future<void> refreshList() => load(force: true);

  void goTo(int p) {
    // Before the first response the page count is unknown: only clamp low.
    final upper = hasLoaded.value ? totalPages.value : p;
    page.value = p.clamp(1, upper < 1 ? 1 : upper);
    load();
  }

  void nextPage() {
    if (hasNext) goTo(page.value + 1);
  }

  void previousPage() {
    if (hasPrevious) goTo(page.value - 1);
  }

  void setSearch(String value) => search.value = value;

  /// Applies the current search without waiting for the debounce
  /// (Enter key, clear button). The debounce that follows is then a no-op.
  void searchNow() => _onSearchSettled(search.value);

  void setFilter(String key, String? value) {
    if (value == null || value.isEmpty) {
      if (!filters.containsKey(key)) return;
      filters.remove(key);
    } else {
      if (filters[key] == value) return;
      filters[key] = value;
    }
    _restart();
  }

  void removeFilter(String key) => setFilter(key, null);

  /// Clears search and every filter in one request.
  void clearFilters() {
    if (!hasActiveQuery) return;
    filters.clear();
    search.value = '';
    _restart();
  }

  void setSort(String field, [SortOrder? newOrder]) {
    final spec = sortSpecs.firstWhereOrNull((s) => s.field == field);
    final nextOrder = newOrder ?? spec?.defaultOrder ?? order.value;
    if (field == sortBy.value && nextOrder == order.value) return;
    sortBy.value = field;
    order.value = nextOrder;
    _restart();
  }

  void toggleOrder() => setSort(sortBy.value, order.value.toggled);

  void setPageSize(int size) {
    if (size == pageSize.value || size < 1) return;
    pageSize.value = size;
    _restart();
  }

  void _restart() {
    page.value = 1;
    load();
  }
}
