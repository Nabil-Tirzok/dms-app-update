import 'package:dms_app/models/visit_filter.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/models/visit_plan_state.dart';
import 'package:dms_app/models/visit_purpose.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/visit_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final visitRepositoryProvider = Provider((ref) => VisitRepo());

final visitFilterProvider = StateProvider<VisitFilter>(
  (ref) => const VisitFilter(),
);

final visitHomeFilterProvider = StateProvider<VisitFilter>(
  (ref) => const VisitFilter(),
);

final visitPlanStateProvider = StateProvider<VisitPlanState>(
  (ref) => VisitPlanState.initial(),
);

final visitSummaryProvider = FutureProvider.autoDispose<VisitSummary>((
  ref,
) async {
  final authInfo = ref.watch(authProvider);
  final repo = ref.read(visitRepositoryProvider);

  return repo.fetchVisitSummary(authInfo.token);
});

final areaVisitProvider = StateProvider<int>((ref) => 0);

final visitPurposesProvider =
    FutureProvider.autoDispose<ApiResult<List<VisitPurpose>>>((ref) async {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(visitRepositoryProvider);

      return repo.fetchVisitPurposes(authInfo.token);
    });

final visitListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<Visit>,
      PaginatedListState<Visit>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(visitRepositoryProvider);
      final filter = ref.watch(visitFilterProvider);

      return PaginatedListNotifier<Visit>(
        limit: 10,
        fetchPage: (offset, limit) {
          return repo.fetchVisitList(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            status: filter.status,
            visitDate: filter.visitDate,
          );
        },
      );
    });

final visitHomeListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<Visit>,
      PaginatedListState<Visit>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(visitRepositoryProvider);
      final filter = ref.watch(visitHomeFilterProvider);

      return PaginatedListNotifier<Visit>(
        limit: 10,
        fetchPage: (offset, limit) {
          return repo.fetchVisitList(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            status: filter.status,
            visitDate: filter.visitDate,
          );
        },
      );
    });

final dashboardVisitListProvider =
    FutureProvider.autoDispose<ResponseList<Visit>>((ref) async {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(visitRepositoryProvider);

      ResponseList<Visit> response = await repo.fetchVisitList(
        token: authInfo.token,
        visitDate: DateTime.now(),
      );

      final sortedItems = [...response.items];

      sortedItems.sort((a, b) {
        final p1 = visitStatusPriority[a.status] ?? 99;
        final p2 = visitStatusPriority[b.status] ?? 99;
        return p1.compareTo(p2);
      });

      return ResponseList(items: sortedItems, totalCount: response.totalCount);
    });

final visitActionLoadingProvider = StateProvider.family<bool, int>(
  (ref, visitId) => false,
);
