import 'package:dms_app/models/delivery_line.dart';
import 'package:dms_app/models/partner_info.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/cupertino.dart';

enum PickingStatus {
  all(null, "All", "All", "All", Color(0xFFFFFFFF), Color(0xFFFFFFFF)),
  partial(
    "confirmed",
    "Partial",
    "Partial Delivery",
    "Partial",
    Color(0xFFF7B65A),
    Color(0xFFF7B65A),
  ),
  pending(
    "assigned",
    "Pending",
    "Not Delivered",
    "Pending",
    Color(0xFFD6A654),
    Color(0xFFB75700),
  ),
  delivered(
    "done",
    "Delivered",
    "Full Delivery",
    "Approved",
    Color(0xFF4DBF7D),
    Color(0xFF208C46),
  ),
  cancel(
    "cancel",
    "Cancel",
    "Cancelled",
    "Rejected",
    Color(0xFFD32F2F),
    Color(0xFFD36A54),
  );

  final String? value;
  final String displayValue;
  final String deliveryDetailsValue;
  final String returnValue;
  final Color color;
  final Color returnTextColor;

  const PickingStatus(
    this.value,
    this.displayValue,
    this.deliveryDetailsValue,
    this.returnValue,
    this.color,
    this.returnTextColor,
  );
  static PickingStatus? fromValue(String? value) {
    final status = value?.toLowerCase();
    return PickingStatus.values
        .where((s) => s.value == status)
        .cast<PickingStatus?>()
        .firstOrNull;
  }
}

class DeliveryPhotoEvidence {
  final int? id;
  final String? name;
  final String? imageUrl;

  DeliveryPhotoEvidence({this.id, this.name, this.imageUrl});

  factory DeliveryPhotoEvidence.fromJson(Map<String, dynamic>? json) {
    if (json == null) return DeliveryPhotoEvidence();
    return DeliveryPhotoEvidence(
      id: JsonParse.asInt(json["id"], "id", json),
      name: JsonParse.asString(json["name"], "name", json),
      imageUrl: JsonParse.asString(json["image_url"], "image_url", json),
    );
  }
}

class Picking {
  final int? id;
  final String? reference;
  final String? sourceDocument;
  final String? saleOrderName;
  final DateTime? deliveryDate;
  final String? fromLocation;
  final String? toLocation;
  final PickingStatus? status;
  final String? statusDisplay;
  final int? totalItems;
  final double? totalQuantity;
  final Partner? partner;
  final List<DeliveryLine>? deliveryLines;
  final String? backorderId;
  final bool? isLocked;
  final String? note;
  final String? secondarySellerName;
  final String? secondaryShopName;
  final String? secondarySellerAddress;
  final int? secondarySellerId;
  final double? totalAmount;
  final DateTime? statusUpdatedAt;
  final String? deliveredBy;
  final List<DeliveryPhotoEvidence>? deliveryPhotoEvidences;

  Picking({
    this.id,
    this.reference,
    this.sourceDocument,
    this.saleOrderName,
    this.deliveryDate,
    this.fromLocation,
    this.toLocation,
    this.status,
    this.statusDisplay,
    this.totalItems,
    this.totalQuantity,
    this.partner,
    this.deliveryLines,
    this.backorderId,
    this.isLocked,
    this.note,
    this.secondarySellerName,
    this.secondarySellerAddress,
    this.secondaryShopName,
    this.secondarySellerId,
    this.totalAmount,
    this.statusUpdatedAt,
    this.deliveredBy,
    this.deliveryPhotoEvidences,
  });

  factory Picking.fromJson(Map<String, dynamic> json) {
    final secondaryInfo = json['secondary_info'];
    try {
      return Picking(
        id: JsonParse.asInt(json['id'], 'id', json),
        reference: JsonParse.asString(json['reference'], 'reference', json),
        sourceDocument: JsonParse.asString(
          json['source_document'],
          'source_document',
          json,
        ),
        saleOrderName: JsonParse.asString(
          json['sale_order_name'],
          'sale_order_name',
          json,
        ),
        deliveryDate: JsonParse.asDateTime(
          json['scheduled_date'],
          'scheduled_date',
          json,
        ),
        fromLocation: JsonParse.asString(
          json['from_location'],
          'from_location',
          json,
        ),
        toLocation: JsonParse.asString(
          json['to_location'],
          'to_location',
          json,
        ),
        status: PickingStatus.fromValue(json['status']?.toString()),
        statusDisplay: JsonParse.asString(
          json['status_display'],
          'status_display',
          json,
        ),
        totalItems: JsonParse.asInt(json['total_items'], 'total_items', json),
        totalQuantity: JsonParse.asDouble(
          json['total_quantity'],
          'total_quantity',
          json,
        ),
        partner: json['partner'] is Map
            ? Partner.fromJson(Map<String, dynamic>.from(json['partner']))
            : null,
        deliveryLines: (json['delivery_lines'] is List)
            ? (json['delivery_lines'] as List)
                  .map(
                    (e) => e is Map
                        ? DeliveryLine.fromJson(Map<String, dynamic>.from(e))
                        : null,
                  )
                  .whereType<DeliveryLine>()
                  .toList()
            : null,
        backorderId: JsonParse.asString(
          json['backorder_id'],
          'backorder_id',
          json,
        ),
        isLocked: JsonParse.asBool(json['is_locked'], 'is_locked', json),
        note: JsonParse.asString(json['note'], 'note', json),
        totalAmount: JsonParse.asDouble(
          json['total_amount'],
          'total_amount',
          json,
        ),
        secondarySellerName: secondaryInfo is Map
            ? JsonParse.asString(
                secondaryInfo['seller_name'],
                'secondary_info.seller_name',
                json,
              )
            : null,
        secondaryShopName: secondaryInfo is Map
            ? JsonParse.asString(
                secondaryInfo['shop_name'],
                'secondary_info.shop_name',
                json,
              )
            : null,
        secondarySellerAddress: secondaryInfo is Map
            ? JsonParse.asString(
                secondaryInfo['seller_address'],
                'secondary_info.seller_address',
                json,
              )
            : null,
        secondarySellerId: secondaryInfo is Map
            ? JsonParse.asInt(
                secondaryInfo['secondary_seller_id'],
                'secondary_info.secondary_seller_id',
                json,
              )
            : null,
        statusUpdatedAt: secondaryInfo is Map
            ? JsonParse.asDateTime(
                json["status_updated_at"],
                "status_updated_at",
                json,
              )
            : null,
        deliveredBy: JsonParse.asString(
          json['delivered_by'],
          'delivered_by',
          json,
        ),
        deliveryPhotoEvidences:
            (json['delivery_photo_evidence'] as List<dynamic>?)
                ?.map(
                  (e) =>
                      DeliveryPhotoEvidence.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            [],
      );
    } catch (e, st) {
      debugPrint(
        '🔥 Error while parsing Picking.fromJson: $e\njson: $json\n$st',
      );
      rethrow;
    }
  }
}
