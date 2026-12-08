/// One page of a list endpoint.
///
/// The backend list envelope is:
/// `{ "success": true, "data": [ ... ],
///    "meta": { "page": 1, "limit": 10, "total": 57, "totalPages": 6 } }`
class Paginated<T> {
  const Paginated({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final List<T> items;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  bool get hasNext => page < totalPages;
  bool get hasPrevious => page > 1;
  bool get isEmpty => items.isEmpty;

  factory Paginated.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) fromItem,
  ) {
    final rawItems = json['data'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map((e) => fromItem(Map<String, dynamic>.from(e)))
              .toList()
        : <T>[];
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : const <String, dynamic>{};

    int asInt(Object? v, int fallback) =>
        v is num ? v.toInt() : int.tryParse('$v') ?? fallback;

    final totalPages = asInt(meta['totalPages'], 1);
    return Paginated(
      items: items,
      page: asInt(meta['page'], 1),
      limit: asInt(meta['limit'], items.length),
      total: asInt(meta['total'], items.length),
      totalPages: totalPages < 1 ? 1 : totalPages,
    );
  }

  static Paginated<T> empty<T>() =>
      Paginated<T>(items: const [], page: 1, limit: 0, total: 0, totalPages: 1);
}
