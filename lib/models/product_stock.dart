import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/material.dart';

enum StockStatus {
  high("high", "Sufficient", Color(0xFF473472)),
  medium("medium", "Running Low", Color(0xFFF7B65A)),
  low("low", "Low Stock", Color.fromARGB(255, 183, 28, 28));

  final String? value;
  final String displayValue;
  final Color color;

  const StockStatus(this.value, this.displayValue, this.color);
  static StockStatus? fromValue(String? value) {
    final status = value?.toLowerCase();
    return StockStatus.values
        .where((s) => s.value == status)
        .cast<StockStatus?>()
        .firstOrNull;
  }
}

class ProductStock {
  final int? id;
  final int? productId;
  final int? partnerId;
  final String? partnerName;
  final String? partnerShopName;
  final UserRole? userRole;
  final String? productName;
  final String? imageUrl;
  final String? productDefaultCode;
  final double? qtyOnHand;
  final StockStatus? status;

  ProductStock({
    this.id,
    this.productId,
    this.partnerId,
    this.partnerName,
    this.partnerShopName,
    this.userRole,
    this.productName,
    this.imageUrl,
    this.productDefaultCode,
    this.qtyOnHand,
    this.status,
  });

  factory ProductStock.fromJson(Map<String, dynamic> json) {
    try {
      return ProductStock(
        id: JsonParse.asInt(json['id'], 'id', json),
        productId: JsonParse.asInt(json['product_id'], 'product_id', json),
        partnerId: JsonParse.asInt(json['partner_id'], 'partner_id', json),
        partnerName: JsonParse.asString(
          json['partner_name'],
          'partner_name',
          json,
        ),
        partnerShopName: JsonParse.asString(
          json['shop_name'],
          'shop_name',
          json,
        ),
        userRole: UserRole.fromValue(json['depot_type']),
        productName: JsonParse.asString(
          json['product_name'],
          'product_name',
          json,
        ),
        imageUrl: JsonParse.asString(json['image_url'], 'image_url', json),
        productDefaultCode: json['product_default_code'] == false
            ? null
            : JsonParse.asString(
                json['product_default_code'],
                'product_default_code',
                json,
              ),

        qtyOnHand: JsonParse.asDouble(json['qty_on_hand'], 'qty_on_hand', json),
        status: StockStatus.fromValue(json['status']),
      );
    } catch (e, st) {
      debugPrint(
        '🔥 Error while parsing ProductStock.fromJson: $e\njson: $json\n$st',
      );
      rethrow;
    }
  }
}
