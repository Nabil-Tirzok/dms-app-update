import 'package:dms_app/models/distributor_stock_filter.dart';
import 'package:dms_app/models/product_stock.dart';
import 'package:dms_app/models/stock_filter.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/stock_repo.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final stockRepositoryProvider = Provider((ref) => StockRepo());

final srStockFilterProvider = StateProvider<StockFilter>(
  (ref) => const StockFilter(limit: 10),
);

final srStockProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<ProductStock>,
      PaginatedListState<ProductStock>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(stockRepositoryProvider);
      final filter = ref.watch(srStockFilterProvider);

      final notifier = PaginatedListNotifier<ProductStock>(
        limit: filter.limit,
        fetchPage: (offset, limit) async {
          try {
            final res = await repo.fetchSrStockList(
              token: authInfo.token,
              categoryId: filter.categoryId?.toString(),
              distributorId: filter.distributorId,
              status: filter.status,
              limit: filter.limit,
              offset: offset,
            );

            final data = res.data as Map<String, dynamic>;
            final items =
                (data['data'] as List?)
                    ?.whereType<Map<String, dynamic>>()
                    .map(ProductStock.fromJson)
                    .toList() ??
                [];

            final totalCount = data['count'] is int
                ? data['count']
                : int.tryParse(data['count']?.toString() ?? '0') ?? 0;

            return ResponseList(items: items, totalCount: totalCount);
          } catch (e) {
            return ResponseList(items: [], totalCount: 0);
          }
        },
      );

      Future.microtask(() => notifier.refresh());

      return notifier;
    });

final distributorWiseStockFilter = StateProvider<DistributorStockFilter>((ref) {
  return const DistributorStockFilter.initial();
});

final distributorWiseSrStockProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<ProductStock>,
      PaginatedListState<ProductStock>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(stockRepositoryProvider);
      final filter = ref.watch(distributorWiseStockFilter);

      final notifier = PaginatedListNotifier<ProductStock>(
        limit: 10,
        fetchPage: (offset, limit) async {
          try {
            final res = await repo.fetchDistributorWiseSrStockList(
              token: authInfo.token,
              categoryId: filter.productCategoryId?.toString(),
              distributorId: filter.distributorId,
              status: filter.status,
              limit: limit,
              offset: offset,
            );

            final data = res.data as Map<String, dynamic>;
            final items =
                (data['data'] as List?)
                    ?.whereType<Map<String, dynamic>>()
                    .map(ProductStock.fromJson)
                    .toList() ??
                [];

            final totalCount = data['count'] is int
                ? data['count']
                : int.tryParse(data['count']?.toString() ?? '0') ?? 0;

            return ResponseList(items: items, totalCount: totalCount);
          } catch (e) {
            return ResponseList(items: [], totalCount: 0);
          }
        },
      );

      Future.microtask(() => notifier.refresh());

      return notifier;
    });
