import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/material.dart';

enum SaleOrderState {
  draft("draft", "Draft", Color.fromARGB(255, 98, 124, 138)),
  sale("sale", "Confirmed", Color(0xFF42A5F5)),
  done("done", "Done", Color(0xFF2E7D32)),
  cancel("cancel", "Cancelled", Color(0xFFC62828));

  final String value;
  final String displayValue;
  final Color color;

  const SaleOrderState(this.value, this.displayValue, this.color);

  static SaleOrderState? fromValue(String? value) {
    final val = value?.toLowerCase();
    return SaleOrderState.values
        .where((s) => s.value == val)
        .cast<SaleOrderState?>()
        .firstOrNull;
  }
}

enum SaleType {
  primary("primary", "Primary", Color(0xFF6977AB)),
  secondary("secondary", "Secondary", Color(0xFF87BAC3));

  final String value;
  final String displayValue;
  final Color color;

  const SaleType(this.value, this.displayValue, this.color);

  static SaleType? fromValue(String? value) {
    final val = value?.toLowerCase();
    return SaleType.values
        .where((s) => s.value == val)
        .cast<SaleType?>()
        .firstOrNull;
  }
}

class Partner {
  final int? id;
  final String? name;
  final String? shopName;
  final String? address;
  final String? phone;

  const Partner({this.id, this.name, this.shopName, this.address, this.phone});

  /// Empty fallback object
  const Partner.empty()
    : id = null,
      name = null,
      shopName = null,
      address = null,
      phone = null;

  factory Partner.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const Partner.empty();

    return Partner(
      id: JsonParse.asInt(json['id'], 'id', json),
      name: JsonParse.asString(json['name'], 'name', json),
      shopName: JsonParse.asString(json['shop_name'], 'shop_name', json),
      address: JsonParse.asString(json['address'], 'address', json),
      phone: JsonParse.asString(json['phone'], 'phone', json),
    );
  }
}

class OrderItem {
  final int? productId;
  final String? productName;
  final String? productDisplayName;
  final String? uomName;
  final String? variantName;
  final double? quantity;
  final double? priceUnit;
  final double? discount;
  final double? priceSubtotal;
  final List<dynamic>? taxIds;

  OrderItem({
    this.productId,
    this.productName,
    this.productDisplayName,
    this.uomName,
    this.variantName,
    this.quantity,
    this.priceUnit,
    this.discount,
    this.priceSubtotal,
    this.taxIds,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    try {
      return OrderItem(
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
        uomName: JsonParse.asString(json['uom_name'], 'uom_name', json),
        variantName: JsonParse.asString(
          json['variant_name'],
          'variant_name',
          json,
        ),
        quantity: JsonParse.asDouble(
          json['product_uom_qty'],
          'product_uom_qty',
          json,
        ),
        priceUnit: JsonParse.asDouble(json['price_unit'], 'price_unit', json),
        discount: JsonParse.asDouble(json['discount'], 'discount', json),
        priceSubtotal: JsonParse.asDouble(
          json['price_subtotal'],
          'price_subtotal',
          json,
        ),
        taxIds: json['tax_ids'] ?? [],
      );
    } catch (e, st) {
      debugPrint('🔥 Error parsing OrderItem: $e\n$json\n$st');
      rethrow;
    }
  }
}

class SaleOrder {
  final int? id;
  final String? name;
  final DateTime? dateOrder;
  final int? totalItem;
  final double? totalQuantity;
  final double? amountTotal;
  final double? paidAmount;
  final SaleType? saleType;
  final SaleOrderState? state;
  final Partner? partner;
  final List<OrderItem>? orderItems;

  SaleOrder({
    this.id,
    this.name,
    this.dateOrder,
    this.totalItem,
    this.totalQuantity,
    this.amountTotal,
    this.paidAmount,
    this.saleType,
    this.state,
    this.partner,
    this.orderItems,
  });

  factory SaleOrder.fromJson(Map<String, dynamic> json) {
    try {
      return SaleOrder(
        id: JsonParse.asInt(json['id'], 'id', json),
        name: JsonParse.asString(json['name'], 'name', json),
        dateOrder: JsonParse.asDateTime(json['date_order'], 'date_order', json),
        totalItem: JsonParse.asInt(json['total_item'], 'total_item', json),
        totalQuantity: JsonParse.asDouble(
          json['total_quantity'],
          'total_quantity',
          json,
        ),
        amountTotal: JsonParse.asDouble(
          json['amount_total'],
          'amount_total',
          json,
        ),
        paidAmount: JsonParse.asDouble(
          json['paid_amount'],
          'paid_amount',
          json,
        ),
        saleType: SaleType.fromValue(json['sale_type']),
        state: SaleOrderState.fromValue(
          JsonParse.asString(json['state'], 'state', json),
        ),
        partner: Partner.fromJson(
          JsonParse.asMap(json['partner'], 'partner', json),
        ),
        orderItems:
            (JsonParse.asList(json['order_items'], 'order_items', json) ??
                    const [])
                .whereType<Map<String, dynamic>>()
                .map(OrderItem.fromJson)
                .toList(),
      );
    } catch (e, st) {
      debugPrint('🔥 Error parsing SaleOrder: $e\n$json\n$st');
      rethrow;
    }
  }
}
