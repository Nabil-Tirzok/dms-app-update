import 'package:dms_app/database/local_order_database.dart';
import 'package:dms_app/models/order_info.dart';

class OfflineOrderRepo {
  final LocalOrderDatabase database;

  OfflineOrderRepo({LocalOrderDatabase? database})
    : database = database ?? LocalOrderDatabase.instance;

  Future<String> saveDraft({
    required String serverKey,
    required OrderInfo order,
    String status = 'pending_sync',
  }) {
    return database.saveOrderDraft(
      serverKey: serverKey,
      order: order,
      status: status,
    );
  }

  Future<List<OfflineOrderDraft>> getDrafts(String serverKey) {
    return database.getOrderDrafts(serverKey);
  }

  Future<void> deleteDraft(String id) => database.deleteOrderDraft(id);
}
