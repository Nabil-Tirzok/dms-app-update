class StockFilter {
  final int? categoryId;
  final String? status;
  final int? distributorId;
  final int limit;

  const StockFilter({
    required this.limit,
    this.categoryId,
    this.status,
    this.distributorId,
  });

  const StockFilter.initial()
    : this(limit: 10, categoryId: null, status: null, distributorId: null);

  static const _sentinel = Object();

  StockFilter copyWith({
    Object? categoryId = _sentinel,
    Object? status = _sentinel,
    Object? distributorId = _sentinel,
    int? limit,
    int? offset,
  }) {
    return StockFilter(
      limit: limit ?? this.limit,
      categoryId: identical(categoryId, _sentinel)
          ? this.categoryId
          : categoryId as int?,
      distributorId: identical(distributorId, _sentinel)
          ? this.distributorId
          : distributorId as int?,
      status: identical(status, _sentinel) ? this.status : status as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockFilter &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId &&
          status == other.status &&
          distributorId == other.distributorId &&
          limit == other.limit;

  @override
  int get hashCode => Object.hash(categoryId, status, distributorId, limit);
}
