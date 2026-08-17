import 'package:dms_app/models/reward_info.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/reward_repo.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final rewardRepoProvider = Provider((ref) => RewardRepo());

final rewardListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<RewardInfo>,
      PaginatedListState<RewardInfo>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(rewardRepoProvider);

      return PaginatedListNotifier<RewardInfo>(
        limit: 10,
        fetchPage: (offset, limit) {
          final res = repo.fetchRewardsTransfer(
            token: authInfo.token,
            offset: offset,
            limit: limit,
          );

          return res;
        },
      );
    });
