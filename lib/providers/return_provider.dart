import 'package:dms_app/models/picking.dart';
import 'package:dms_app/models/return_filter.dart';
import 'package:dms_app/models/return_summary_info.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/return_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final returnRepoProvider = Provider((ref) => ReturnRepo());

final returnFilterProvider = StateProvider<ReturnFilter>(
  (ref) => const ReturnFilter(),
);

final returnSummaryProvider =
    FutureProvider.autoDispose<ApiResult<ReturnSummaryInfo>>((ref) {
      final repo = ref.read(returnRepoProvider);
      final authInfo = ref.watch(authProvider);

      return repo.fetchReturnSummary(token: authInfo.token);
    });

final homeReturnListProvider =
    FutureProvider.autoDispose<ResponseList<Picking>>((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(returnRepoProvider);

      return repo.fetchReturns(token: authInfo.token, limit: 3);
    });

final returnPaginatedListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<Picking>,
      PaginatedListState<Picking>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(returnRepoProvider);
      final filter = ref.watch(returnFilterProvider);

      return PaginatedListNotifier<Picking>(
        limit: 10,
        fetchPage: (offset, limit) {
          return repo.fetchReturns(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            status: filter.status,
            reference: filter.reference,
          );
        },
      );
    });
