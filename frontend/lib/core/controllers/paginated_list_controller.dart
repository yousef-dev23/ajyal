import 'package:get/get.dart';

import '../../app/config/app_config.dart';
import '../api/api_exception.dart';
import '../api/paginated.dart';

/// Base controller for every list screen: search, filters, sort and paging.
///
/// Every list endpoint accepts
/// `?page=1&limit=10&search=...&sortBy=createdAt&order=desc` plus filters.
/// A feature controller only implements [fetchPage].
abstract class PaginatedListController<T> extends GetxController {
  final items = <T>[].obs;
  final isLoading = false.obs;
  final error = RxnString();

  final page = 1.obs;
  final totalPages = 1.obs;
  final total = 0.obs;

  final search = ''.obs;
  final sortBy = 'createdAt'.obs;
  final order = 'desc'.obs;
  final filters = <String, String>{}.obs;

  int get pageSize => AppConfig.defaultPageSize;

  /// Ignores responses from requests that a newer request has superseded.
  int _requestId = 0;

  Future<Paginated<T>> fetchPage(Map<String, dynamic> params);

  bool get isEmpty => !isLoading.value && error.value == null && items.isEmpty;
  bool get hasActiveQuery => search.value.isNotEmpty || filters.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    debounce<String>(
      search,
      (_) => goTo(1),
      time: const Duration(milliseconds: 400),
    );
    load();
  }

  Map<String, dynamic> get queryParams => {
    'page': page.value,
    'limit': pageSize,
    if (search.value.trim().isNotEmpty) 'search': search.value.trim(),
    'sortBy': sortBy.value,
    'order': order.value,
    ...filters,
  };

  Future<void> load() async {
    final requestId = ++_requestId;
    isLoading.value = true;
    error.value = null;
    try {
      final result = await fetchPage(queryParams);
      if (requestId != _requestId) return;
      items.assignAll(result.items);
      totalPages.value = result.totalPages;
      total.value = result.total;
      // The page may no longer exist after a delete; step back once.
      if (result.items.isEmpty && page.value > result.totalPages) {
        page.value = result.totalPages;
        await load();
      }
    } catch (e) {
      if (requestId != _requestId) return;
      error.value = ApiException.from(e).message;
    } finally {
      if (requestId == _requestId) isLoading.value = false;
    }
  }

  Future<void> refreshList() => load();

  void goTo(int p) {
    page.value = p < 1 ? 1 : p;
    load();
  }

  void setSearch(String value) => search.value = value;

  void setFilter(String key, String? value) {
    if (value == null || value.isEmpty) {
      filters.remove(key);
    } else {
      filters[key] = value;
    }
    goTo(1);
  }

  void clearFilters() {
    filters.clear();
    search.value = '';
    goTo(1);
  }

  void setSort(String by, String ord) {
    sortBy.value = by;
    order.value = ord;
    goTo(1);
  }
}
