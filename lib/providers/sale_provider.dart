import 'package:dms_app/models/sale_order_filter.dart';
import 'package:dms_app/models/sale_order_info.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/sale_repo.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final saleOrderRepositoryProvider = Provider((ref) => SaleRepo());

final saleOrderFilterProvider = StateProvider<SaleOrderFilter>(
  (ref) => SaleOrderFilter(),
);

final saleOrderListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<SaleOrder>,
      PaginatedListState<SaleOrder>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(saleOrderRepositoryProvider);
      final filter = ref.watch(saleOrderFilterProvider);

      return PaginatedListNotifier<SaleOrder>(
        limit: 10,
        fetchPage: (offset, limit) {
          return repo.fetchSaleOrders(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            state: filter.state,
            orderName: filter.orderName,
          );
        },
      );
    });
