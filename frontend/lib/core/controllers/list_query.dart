import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

enum SortOrder {
  asc,
  desc;

  SortOrder get toggled => this == asc ? desc : asc;
}

/// One immutable request for a page of a list: paging, search, sort and
/// filters. Repositories translate it to their data source (query string
/// for the API, in-memory filtering for mocks).
@immutable
class ListQuery {
  const ListQuery({
    this.page = 1,
    this.limit = 10,
    this.search = '',
    this.sortBy = 'createdAt',
    this.order = SortOrder.desc,
    this.filters = const {},
  });

  final int page;
  final int limit;

  /// Already trimmed; empty means no search.
  final String search;
  final String sortBy;
  final SortOrder order;

  /// Filter key → selected value. Absent key means "all".
  final Map<String, String> filters;

  String? filter(String key) => filters[key];

  /// Conventional query-string form
  /// (`page`, `limit`, `search`, `sortBy`, `order`, then each filter).
  /// The final parameter names must match the backend contract.
  Map<String, dynamic> toQueryParameters() => {
    'page': page,
    'limit': limit,
    if (search.isNotEmpty) 'search': search,
    'sortBy': sortBy,
    'order': order.name,
    ...filters,
  };

  @override
  bool operator ==(Object other) =>
      other is ListQuery &&
      other.page == page &&
      other.limit == limit &&
      other.search == search &&
      other.sortBy == sortBy &&
      other.order == order &&
      mapEquals(other.filters, filters);

  @override
  int get hashCode => Object.hash(
    page,
    limit,
    search,
    sortBy,
    order,
    Object.hashAllUnordered(filters.entries.map((e) => '${e.key}=${e.value}')),
  );

  @override
  String toString() => 'ListQuery(${toQueryParameters()})';
}

/// A selectable value of a [FilterSpec]. [label] is already translated.
class FilterOption {
  const FilterOption(this.value, this.label);
  final String value;
  final String label;
}

/// Describes one filter control (status, category, organization...).
class FilterSpec {
  const FilterSpec({
    required this.key,
    required this.label,
    required this.options,
    this.icon,
  });

  final String key;
  final String label;
  final List<FilterOption> options;
  final IconData? icon;

  String? labelFor(String? value) {
    for (final o in options) {
      if (o.value == value) return o.label;
    }
    return null;
  }
}

/// A sortable field. [label] is already translated.
class SortSpec {
  const SortSpec({
    required this.field,
    required this.label,
    this.defaultOrder = SortOrder.desc,
  });

  final String field;
  final String label;
  final SortOrder defaultOrder;
}
