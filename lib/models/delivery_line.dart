import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/cupertino.dart';

class DeliveryLine {
  final int? moveId;
  final int? productId;
  final String? productName;
  final String? productDisplayName;
  final double? productUomQty;
  final double? quantityDone;
  final double? initQuantity;
  final double? remainingQty;
  final String? productUom;
  final String? state;
  final String? image;

  DeliveryLine({
    this.moveId,
    this.productId,
    this.productName,
    this.productDisplayName,
    this.productUomQty,
    this.quantityDone,
    this.initQuantity,
    this.remainingQty,
    this.productUom,
    this.state,
    this.image,
  });

  factory DeliveryLine.fromJson(Map<String, dynamic> json) {
    final qty = JsonParse.asDouble(
      json['quantity_done'],
      'quantity_done',
      json,
    );
    try {
      return DeliveryLine(
        moveId: JsonParse.asInt(json['move_id'], 'move_id', json),
        productId: JsonParse.asInt(json['product_id'], 'product_id', json),
        productName: JsonParse.asString(
          json['product_name'],
          'product_name',
          json,
        ),
        productDisplayName: JsonParse.asString(
          json['product_display_name'],
          'product_display_name',
          json,
        ),
        productUomQty: JsonParse.asDouble(
          json['product_uom_qty'],
          'product_uom_qty',
          json,
        ),
        remainingQty: JsonParse.asDouble(
          json['remaining_qty'],
          'remaining_qty',
          json,
        ),
        quantityDone: qty,
        initQuantity: qty,
        productUom: JsonParse.asString(
          json['product_uom'],
          'product_uom',
          json,
        ),
        state: JsonParse.asString(json['state'], 'state', json),
        image: JsonParse.asString(json['product_image_url'], 'image', json),
      );
    } catch (e, st) {
      debugPrint(
        '🔥 Error parsing DeliveryLine.fromJson: $e\njson: $json\n$st',
      );
      rethrow;
    }
  }

  DeliveryLine copyWithQuantityDelivered({double? quantityDelivered}) {
    return DeliveryLine(
      moveId: moveId,
      productId: productId,
      productName: productName,
      productDisplayName: productDisplayName,
      productUomQty: productUomQty,
      quantityDone: quantityDelivered,
      initQuantity: initQuantity,
      productUom: productUom,
      state: state,
    );
  }
}
