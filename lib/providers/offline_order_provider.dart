import 'package:dms_app/database/local_order_database.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/repositories/offline_order_repo.dart';
import 'package:dms_app/repositories/offline_order_sync_repo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final offlineOrderRepositoryProvider = Provider<OfflineOrderRepo>(
  (ref) => OfflineOrderRepo(),
);

final offlineOrderSyncRepositoryProvider = Provider<OfflineOrderSyncRepo>(
  (ref) => OfflineOrderSyncRepo(),
);

final offlineOrderDraftsProvider =
    FutureProvider.autoDispose<List<OfflineOrderDraft>>((ref) {
      final authInfo = ref.watch(authProvider);
      final serverInfo = ref.watch(serverProvider);
      final repository = ref.read(offlineOrderRepositoryProvider);
      final serverKey = LocalOrderDatabase.scopeFor(
        serverUrl: serverInfo.baseUrl,
        login: authInfo.login,
      );
      return repository.getDrafts(serverKey);
    });
