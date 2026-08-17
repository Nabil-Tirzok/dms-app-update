import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/legacy.dart';

class ResponseList<T> {
  final List<T> items;
  final int totalCount;

  ResponseList({required this.items, required this.totalCount});
}

typedef FetchPageCallback<T> =
    Future<ResponseList<T>> Function(int offset, int limit);

class PaginatedListNotifier<T> extends StateNotifier<PaginatedListState<T>> {
  final int limit;
  final FetchPageCallback<T> fetchPage;
  bool _isDisposed = false;

  PaginatedListNotifier({required this.limit, required this.fetchPage})
    : super(PaginatedListState(hasMore: true)) {
    loadInitial();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> loadInitial() async {
    if (_isDisposed || state.isLoading) return;

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      items: [],
      offset: 0,
      hasMore: true,
    );

    try {
      final result = await fetchPage(0, limit);

      if (_isDisposed) return;

      state = state.copyWith(
        items: result.items,
        isLoading: false,
        hasMore: result.items.length < result.totalCount,
        offset: result.items.length,
        totalCount: result.totalCount,
      );
    } catch (e, stackTrace) {
      if (_isDisposed) return;

      print('Error loading initial page: $e');
      print('Stack trace: $stackTrace');

      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMore() async {
    if (_isDisposed || state.isLoading || !state.hasMore) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final result = await fetchPage(state.offset, limit);

      if (_isDisposed) return;

      final allItems = [...state.items, ...result.items];
      state = state.copyWith(
        items: allItems,
        isLoading: false,
        hasMore: allItems.length < result.totalCount,
        offset: allItems.length,
        totalCount: result.totalCount,
      );
    } catch (e, stackTrace) {
      if (_isDisposed) return;

      print('Error loading more items: $e');
      print('Stack trace: $stackTrace');

      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void refresh() {
    loadInitial();
  }

  void reset() {
    if (_isDisposed) return;
    state = PaginatedListState(hasMore: true);
    loadInitial();
  }
}
