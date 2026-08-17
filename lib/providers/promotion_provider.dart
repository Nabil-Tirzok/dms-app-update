import 'package:dms_app/models/promotion.dart';
import 'package:dms_app/models/promotion_filter.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/promotion_repo.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final promotionRepoProvider = Provider((ref) => PromotionRepo());
final promotionFilterProvider = StateProvider<PromotionFilter>(
  (ref) => const PromotionFilter(),
);
final promotionSummaryProvider = StateProvider<PromotionSummary>(
  (ref) => PromotionSummary(active: 0, upcoming: 0),
);

final promotionPaginatedListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<Promotion>,
      PaginatedListState<Promotion>
    >((ref) {
      final repo = ref.read(promotionRepoProvider);
      final filter = ref.watch(promotionFilterProvider);
      final authInfo = ref.watch(authProvider);

      return PaginatedListNotifier<Promotion>(
        limit: 10,
        fetchPage: (offset, limit) async {
          PromotionData data = await repo.fetchPromotions(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            targetPartner: filter.targetPartner,
            status: filter.status,
          );
          ref.read(promotionSummaryProvider.notifier).state = PromotionSummary(
            active: data.summary.active,
            upcoming: data.summary.upcoming,
          );
          return ResponseList<Promotion>(
            items: data.promotions,
            totalCount: data.totalCount,
          );
        },
      );
    });
