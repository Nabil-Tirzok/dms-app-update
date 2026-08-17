import 'package:dms_app/models/leave_filter.dart';
import 'package:dms_app/models/leave_request_model.dart';
import 'package:dms_app/models/leave_types.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/leave_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final leaveRepoProvider = Provider((ref) => LeaveRepo());

final leaveTypesProvider = FutureProvider.autoDispose((ref) async {
  final authInfo = ref.watch(authProvider);
  final repo = ref.read(leaveRepoProvider);

  final ApiResult<List<LeaveTypeModel>> leaveTypes = await repo.getLeaveTypes(
    token: authInfo.token,
  );
  return leaveTypes;
});

final leaveFilterProvider = StateProvider<LeaveFilter>(
  (ref) => const LeaveFilter(),
);

final leaveListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<LeaveRequestModel>,
      PaginatedListState<LeaveRequestModel>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(leaveRepoProvider);
      final filter = ref.watch(leaveFilterProvider);

      return PaginatedListNotifier<LeaveRequestModel>(
        limit: 10,
        fetchPage: (offset, limit) async {
          ApiResult<List<LeaveRequestModel>> leaveResult = await repo.getLeaves(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            state: filter.status,
          );

          return ResponseList<LeaveRequestModel>(
            items: leaveResult.data ?? [],
            totalCount: leaveResult.totalCount,
          );
        },
      );
    });
