/// Hasil paginasi dari REST API Laravel.
class Paginated<T> {
  const Paginated({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;

  bool get hasMore => currentPage < lastPage;

  static Paginated<T> fromJson<T>(
    dynamic json,
    T Function(Map<String, dynamic>) mapper,
  ) {
    final map = (json as Map).cast<String, dynamic>();
    final data = (map['data'] as List? ?? const [])
        .map((item) => mapper((item as Map).cast<String, dynamic>()))
        .toList();

    return Paginated<T>(
      items: data,
      currentPage: (map['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (map['last_page'] as num?)?.toInt() ?? 1,
      total: (map['total'] as num?)?.toInt() ?? data.length,
      perPage: (map['per_page'] as num?)?.toInt() ?? data.length,
    );
  }
}
