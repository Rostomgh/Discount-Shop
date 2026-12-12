import 'errors.dart';

/// The "data" object of an API answer: {"data": {...}}. Throws an
/// [ApiException] when the answer has none.
Map<String, dynamic> dataObject(Map<String, dynamic> body) {
  final data = body['data'];
  if (data is Map<String, dynamic>) return data;
  throw const ApiException(ApiErrorType.unknown);
}

/// One page of a list, as the API sends it: {"data": [...], "pagination":
/// {"current_page": 1, "per_page": 20, "total": 42, "total_pages": 3}}.
class Paginated<T> {
  const Paginated({
    required this.items,
    this.page = 1,
    this.totalPages = 1,
    this.total = 0,
  });

  /// Reads [body]; [item] builds one element from its JSON object.
  factory Paginated.fromJson(
    Map<String, dynamic> body,
    T Function(Map<String, dynamic> json) item,
  ) {
    final data = body['data'];
    if (data is! List) throw const ApiException(ApiErrorType.unknown);
    final items = data.whereType<Map<String, dynamic>>().map(item).toList();
    final pagination = body['pagination'];
    int read(String key, int fallback) => pagination is Map
        ? (pagination[key] as num?)?.toInt() ?? fallback
        : fallback;
    return Paginated(
      items: items,
      page: read('current_page', 1),
      totalPages: read('total_pages', 1),
      total: read('total', items.length),
    );
  }

  final List<T> items;
  final int page;
  final int totalPages;

  /// Items on every page.
  final int total;

  bool get hasMore => page < totalPages;

  /// Loads every page with [loadPage] (1, 2, ...) and returns all the items.
  static Future<List<T>> all<T>(
    Future<Paginated<T>> Function(int page) loadPage,
  ) async {
    final items = <T>[];
    for (var page = 1, pages = 1; page <= pages; page++) {
      final result = await loadPage(page);
      items.addAll(result.items);
      pages = result.totalPages;
    }
    return items;
  }
}
