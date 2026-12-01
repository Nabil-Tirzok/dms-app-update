import 'package:dms_app/database/local_order_database.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/models/partner_filter.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/repositories/partner_repo.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final distributorFilterProvider = StateProvider<DistributorFilter>(
  (ref) => const DistributorFilter(),
);

final distributorRepositoryProvider = Provider<PartnerRepo>((ref) {
  return PartnerRepo();
});

final distributorListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<PartnerDetailedInfo>,
      PaginatedListState<PartnerDetailedInfo>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final serverInfo = ref.watch(serverProvider);
      final repo = ref.read(distributorRepositoryProvider);
      final filter = ref.watch(distributorFilterProvider);
      final cacheScope = LocalOrderDatabase.scopeFor(
        serverUrl: serverInfo.baseUrl,
        login: authInfo.login,
      );

      return PaginatedListNotifier<PartnerDetailedInfo>(
        limit: 10,
        fetchPage: (offset, limit) {
          return repo.fetchDistributors(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            name: filter.name,
            appRole: filter.appRole,
            isDue: filter.isDue,
            cacheScope: cacheScope,
            preferCache: serverInfo.status != ServerStatus.connected,
          );
        },
      );
    });

final roleWiseDistributorProvider = FutureProvider<List<PartnerDetailedInfo>>((
  ref,
) async {
  final authInfo = ref.watch(authProvider);
  final serverInfo = ref.watch(serverProvider);
  final repo = ref.read(distributorRepositoryProvider);
  final filter = ref.watch(distributorFilterProvider);

  final response = await repo.fetchDistributors(
    token: authInfo.token,
    name: filter.name,
    appRole: filter.appRole,
    cacheScope: LocalOrderDatabase.scopeFor(
      serverUrl: serverInfo.baseUrl,
      login: authInfo.login,
    ),
    preferCache: serverInfo.status != ServerStatus.connected,
  );

  return response.items;
});
