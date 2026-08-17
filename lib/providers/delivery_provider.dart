import 'package:dms_app/models/delivery_filter.dart';
import 'package:dms_app/models/delivery_line.dart';
import 'package:dms_app/models/delivery_state_info.dart';
import 'package:dms_app/models/partner_info.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/repositories/delivery_repo.dart';
import 'package:dms_app/utils/image_converter.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:image_picker/image_picker.dart';

final deliveryRepositoryProvider = Provider((ref) => DeliveryRepo());
final deliveryFilterProvider = StateProvider<DeliveryFilter>(
  (ref) => const DeliveryFilter(),
);

final deliveryStateProvider =
    StateNotifierProvider<DeliveryStateNotifier, DeliveryStateInfo>(
      (ref) => DeliveryStateNotifier(),
    );

final deliveryListProvider =
    StateNotifierProvider.autoDispose<
      PaginatedListNotifier<Picking>,
      PaginatedListState<Picking>
    >((ref) {
      final authInfo = ref.watch(authProvider);
      final repo = ref.read(deliveryRepositoryProvider);
      final filter = ref.watch(deliveryFilterProvider);

      return PaginatedListNotifier<Picking>(
        limit: 10,
        fetchPage: (offset, limit) {
          return repo.fetchDeliveries(
            token: authInfo.token,
            offset: offset,
            limit: limit,
            status: filter.status,
            orderId: filter.orderId,
          );
        },
      );
    });

class DeliveryStateNotifier extends StateNotifier<DeliveryStateInfo> {
  DeliveryStateNotifier() : super(DeliveryStateInfo());

  void setPicking({
    required int pickingId,
    required Partner? partner,
    required List<DeliveryLine>? lines,
    String? sellerName,
    int? sellerId,
    String? sellerShopName,
    String? sellerAddress,
  }) {
    state = state.copyWith(
      pickingId: pickingId,
      partner: partner,
      deliveryLines: lines,
      sellerName: sellerName,
      sellerId: sellerId,
      sellerShopName: sellerShopName,
      sellerAddress: sellerAddress,
    );
  }

  void updateDeliveredQuantity(int moveId, double quantity) {
    final lines = state.deliveryLines;

    state = state.copyWith(
      deliveryLines: [
        for (final line in lines)
          if (line.moveId == moveId)
            line.copyWithQuantityDelivered(quantityDelivered: quantity)
          else
            line,
      ],
    );
  }

  void setNotes(String? notes) {
    state = state.copyWith(notes: notes);
  }

  Future<void> addAttachment(List<XFile> images) async {
    final attachments = await Future.wait(
      images.map((image) async {
        return Attachment(image: await imageToBase64(image), name: image.name);
      }),
    );

    state = state.copyWith(attachments: attachments);
  }

  void reset() {
    state = DeliveryStateInfo();
  }
}
