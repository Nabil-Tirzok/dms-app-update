import 'package:dms_app/models/delivery_line.dart';
import 'package:dms_app/models/partner_info.dart';

class Attachment {
  final String name;
  final String image;

  Attachment({required this.name, required this.image});

  Attachment copyWith({String? name, String? image}) {
    return Attachment(name: name ?? this.name, image: image ?? this.image);
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'image': image};
  }
}

class DeliveryStateInfo {
  final int? pickingId;
  final Partner? partner;
  final String? sellerName;
  final int? sellerId;
  final String? sellerShopName;
  final String? sellerAddress;
  final List<DeliveryLine> deliveryLines;
  final String? notes;
  final List<Attachment> attachments;

  DeliveryStateInfo({
    this.pickingId,
    this.partner,
    this.deliveryLines = const [],
    this.notes,
    this.attachments = const [],
    this.sellerName,
    this.sellerId,
    this.sellerShopName,
    this.sellerAddress,
  });

  DeliveryStateInfo copyWith({
    int? pickingId,
    Partner? partner,
    List<DeliveryLine>? deliveryLines,
    String? notes,
    List<Attachment>? attachments,
    String? sellerName,
    int? sellerId,
    String? sellerShopName,
    String? sellerAddress,
  }) {
    return DeliveryStateInfo(
      pickingId: pickingId ?? this.pickingId,
      partner: partner ?? this.partner,
      deliveryLines: deliveryLines ?? this.deliveryLines,
      notes: notes ?? this.notes,
      attachments: attachments ?? this.attachments,
      sellerName: sellerName ?? this.sellerName,
      sellerId: sellerId ?? this.sellerId,
      sellerShopName: sellerShopName ?? this.sellerShopName,
      sellerAddress: sellerAddress ?? this.sellerAddress,
    );
  }

  Map<String, dynamic> toDeliveryCreateJson() {
    return {
      'picking_id': pickingId,
      'lines': deliveryLines
          .map(
            (delivery) => {
              'move_id': delivery.moveId,
              'quantity_done': delivery.quantityDone,
            },
          )
          .toList(),
      'notes': notes,
      'images': attachments.map((image) => image.toJson()).toList(),
    };
  }
}
