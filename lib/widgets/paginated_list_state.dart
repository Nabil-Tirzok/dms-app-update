class PaginatedListState<T> {
  final List<T> items;
  final bool isLoading;
  final int? totalCount;
  final bool hasMore;
  final int offset;
  final String? error;
  final bool clearError;

  PaginatedListState({
    List<T>? items,
    this.isLoading = false,
    this.totalCount,
    this.hasMore = true,
    this.offset = 0,
    this.error,
    this.clearError = true,
  }) : items = items ?? <T>[];

  PaginatedListState<T> copyWith({
    List<T>? items,
    bool? isLoading,
    int? totalCount,
    bool? hasMore,
    int? offset,
    String? error,
    bool? clearError,
  }) {
    return PaginatedListState<T>(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      totalCount: totalCount ?? this.totalCount,
      hasMore: hasMore ?? this.hasMore,
      offset: offset ?? this.offset,
      error: error ?? this.error,
      clearError: clearError ?? this.clearError,
    );
  }
}
