import 'dart:async';

import 'package:ajyal/core/api/api_exception.dart';
import 'package:ajyal/core/api/paginated.dart';
import 'package:ajyal/core/controllers/list_query.dart';
import 'package:ajyal/core/controllers/paginated_list_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Serves 25 numbered items; each request can be held open with a
/// completer to simulate slow or out-of-order responses.
class _NumbersController extends PaginatedListController<int> {
  final queries = <ListQuery>[];
  final pending = <Completer<void>>[];
  bool holdRequests = false;
  bool fail = false;

  @override
  List<SortSpec> get sortSpecs => const [
    SortSpec(field: 'createdAt', label: 'Newest'),
    SortSpec(field: 'title', label: 'Title', defaultOrder: SortOrder.asc),
  ];

  @override
  Future<Paginated<int>> fetchPage(ListQuery query) async {
    queries.add(query);
    if (holdRequests) {
      final c = Completer<void>();
      pending.add(c);
      await c.future;
    }
    if (fail) throw const ApiException('boom');
    final all = [
      for (var i = 1; i <= 25; i++)
        if (query.search.isEmpty || '$i'.contains(query.search)) i,
    ];
    final start = (query.page - 1) * query.limit;
    final items = start >= all.length
        ? <int>[]
        : all.sublist(start, (start + query.limit).clamp(0, all.length));
    return Paginated(
      items: items,
      page: query.page,
      limit: query.limit,
      total: all.length,
      totalPages: all.isEmpty ? 1 : (all.length / query.limit).ceil(),
    );
  }
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  late _NumbersController c;

  setUp(() {
    Get.reset();
    Get.testMode = true;
    c = Get.put(_NumbersController());
  });

  tearDown(Get.reset);

  test('loads the first page with the default sort', () async {
    await _flush();
    expect(c.items, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    expect(c.total.value, 25);
    expect(c.totalPages.value, 3);
    expect(c.hasLoaded.value, isTrue);
    expect(c.queries.single.sortBy, 'createdAt');
    expect(c.queries.single.order, SortOrder.desc);
  });

  test('next/previous respect the bounds', () async {
    await _flush();
    expect(c.hasPrevious, isFalse);
    c.nextPage();
    await _flush();
    c.nextPage();
    await _flush();
    expect(c.page.value, 3);
    expect(c.hasNext, isFalse);
    c.nextPage(); // ignored
    await _flush();
    expect(c.queries, hasLength(3));
    expect(c.items, [21, 22, 23, 24, 25]);
  });

  test('filters, sort and page size reset to page 1', () async {
    await _flush();
    c.goTo(2);
    await _flush();
    c.setFilter('status', 'ACTIVE');
    await _flush();
    expect(c.page.value, 1);
    expect(c.queries.last.filters, {'status': 'ACTIVE'});

    c.goTo(2);
    await _flush();
    c.setSort('title');
    await _flush();
    expect(c.queries.last.page, 1);
    expect(c.queries.last.order, SortOrder.asc, reason: 'spec default');

    c.goTo(2);
    await _flush();
    c.setPageSize(20);
    await _flush();
    expect(c.queries.last.page, 1);
    expect(c.queries.last.limit, 20);
  });

  test('setting a filter to its current value sends no request', () async {
    await _flush();
    c.setFilter('status', 'ACTIVE');
    await _flush();
    final count = c.queries.length;
    c.setFilter('status', 'ACTIVE');
    c.removeFilter('category'); // not set
    await _flush();
    expect(c.queries, hasLength(count));
  });

  test('search is debounced and returns to page 1', () async {
    await _flush();
    c.goTo(2);
    await _flush();
    final before = c.queries.length;
    c.setSearch('1');
    c.setSearch('12');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(c.queries, hasLength(before), reason: 'still debouncing');
    await Future<void>.delayed(PaginatedListController.searchDebounce);
    await _flush();
    expect(c.queries, hasLength(before + 1));
    expect(c.queries.last.search, '12');
    expect(c.queries.last.page, 1);
    expect(c.items, [12]);
  });

  test(
    'searchNow skips the debounce, and the debounce then does nothing',
    () async {
      await _flush();
      c.setSearch('2');
      c.searchNow();
      await _flush();
      final count = c.queries.length;
      expect(c.queries.last.search, '2');
      await Future<void>.delayed(
        PaginatedListController.searchDebounce +
            const Duration(milliseconds: 50),
      );
      expect(c.queries, hasLength(count));
    },
  );

  test('clearFilters resets search and filters in a single request', () async {
    await _flush();
    c.setFilter('status', 'ACTIVE');
    c.setSearch('1');
    c.searchNow();
    await _flush();
    final count = c.queries.length;
    c.clearFilters();
    await Future<void>.delayed(
      PaginatedListController.searchDebounce + const Duration(milliseconds: 50),
    );
    expect(c.queries, hasLength(count + 1));
    expect(c.queries.last.filters, isEmpty);
    expect(c.queries.last.search, isEmpty);
  });

  test('an identical request already in flight is not sent again', () async {
    await _flush();
    c.holdRequests = true;
    c.refreshList();
    c.load();
    c.load();
    await _flush();
    expect(c.pending, hasLength(1));
    c.pending.single.complete();
    await _flush();
  });

  test('a slow outdated response never overwrites a newer one', () async {
    await _flush();
    c.holdRequests = true;
    c.setFilter('status', 'A'); // request #1 (slow)
    c.setFilter('status', 'B'); // request #2
    await _flush();
    expect(c.pending, hasLength(2));

    c.pending[1].complete(); // newer finishes first
    await _flush();
    expect(c.isLoading.value, isFalse);
    final newer = c.items.toList();

    c.pending[0].complete(); // stale finishes last
    await _flush();
    expect(c.items, newer);
    expect(c.isLoading.value, isFalse);
    expect(c.queries.last.filters['status'], 'B');
  });

  test('errors are exposed and cleared by a successful retry', () async {
    await _flush();
    c.fail = true;
    await c.refreshList();
    expect(c.error.value, 'boom');
    expect(c.items, isNotEmpty, reason: 'previous items stay visible');
    c.fail = false;
    await c.refreshList();
    expect(c.error.value, isNull);
  });

  test('steps back when the current page no longer exists', () async {
    await _flush();
    c.goTo(3);
    await _flush();
    // Narrow the data so only one page remains, while staying on page 3.
    c.page.value = 3;
    c.search.value = '2'; // 2, 12, 20-25 → 8 items, 1 page
    await c.load();
    expect(c.page.value, 1);
    expect(c.items, isNotEmpty);
  });

  test('workers stop when the controller is disposed', () async {
    await _flush();
    final count = c.queries.length;
    Get.delete<_NumbersController>();
    c.search.value = '9';
    await Future<void>.delayed(
      PaginatedListController.searchDebounce + const Duration(milliseconds: 50),
    );
    expect(c.queries, hasLength(count));
  });

  test('ListQuery equality and query parameters', () {
    const a = ListQuery(page: 2, search: 'x', filters: {'s': '1'});
    const b = ListQuery(page: 2, search: 'x', filters: {'s': '1'});
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a.toQueryParameters(), {
      'page': 2,
      'limit': 10,
      'search': 'x',
      'sortBy': 'createdAt',
      'order': 'desc',
      's': '1',
    });
    expect(const ListQuery().toQueryParameters().containsKey('search'), false);
  });
}
