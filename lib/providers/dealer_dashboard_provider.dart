import 'package:dms_app/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:dms_app/models/dealer_dashboard_data.dart';
import 'package:dms_app/models/dealer_dashboard_summary.dart';
import 'package:dms_app/models/product_stock.dart';
import 'package:dms_app/models/stock_filter.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/dealer_dashboard_repo.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final dealerDashboardSummaryRepositoryProvider = Provider(
  (ref) => DealerDashboardRepo(),
);

final dealerStockFilterProvider = StateProvider<StockFilter>(
  (ref) => const StockFilter(limit: 10),
);

final dealerDashboardProvider = FutureProvider.autoDispose<DealerDashboardData>(
  (ref) async {
    final authInfo = ref.watch(authProvider);
    final repo = ref.read(dealerDashboardSummaryRepositoryProvider);

    late final Response res;
    try {
      res = await repo.getDashboardSummary(
        token: authInfo.token,
        dashboard: true,
        limit: 3,
      );
    } on DioException catch (error) {
      if (!ApiClient.isConnectionFailure(error)) rethrow;
      return DealerDashboardData(isOffline: true);
    }
    final data = res.data;

    return DealerDashboardData(
      summary: data['summary'] != null
          ? DealerDashboardSummary.fromJson(
              data['summary'] as Map<String, dynamic>,
            )
          : null,

      stocks:
          (data['data'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(ProductStock.fromJson)
              .toList() ??
          [],

      lowStocks:
          (data['low_stock'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(ProductStock.fromJson)
              .toList() ??
          [],
    );
  },
);

final dealerStockProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<ProductStock>,
      PaginatedListState<ProductStock>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(dealerDashboardSummaryRepositoryProvider);
      final filter = ref.watch(dealerStockFilterProvider);

      final notifier = PaginatedListNotifier<ProductStock>(
        limit: filter.limit,
        fetchPage: (offset, limit) async {
          try {
            final res = await repo.getDashboardSummary(
              token: authInfo.token,
              categoryId: filter.categoryId?.toString(),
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
