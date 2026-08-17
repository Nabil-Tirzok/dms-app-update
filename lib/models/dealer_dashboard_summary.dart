import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/foundation.dart';

class DealerDashboardSummary {
  final int? totalPoints;
  final double? pointOnTransfer;
  final double? pointDisbursed;
  final int? totalProductsCount;
  final int? totalLowStockCount;
  final double? totalValue;
  final String? srPhone;

  DealerDashboardSummary({
    this.totalPoints,
    this.pointOnTransfer,
    this.pointDisbursed,
    this.totalProductsCount,
    this.totalLowStockCount,
    this.totalValue,
    this.srPhone,
  });

  factory DealerDashboardSummary.fromJson(Map<String, dynamic> json) {
    try {
      return DealerDashboardSummary(
        totalPoints: JsonParse.asInt(
          json['total_points'],
          'total_points',
          json,
        ),
        pointOnTransfer: JsonParse.asDouble(
          json['point_on_transfer'],
          'point_on_transfer',
          json,
        ),
        pointDisbursed: JsonParse.asDouble(
          json['point_disbursed'],
          'point_disbursed',
          json,
        ),
        totalProductsCount: JsonParse.asInt(
          json['total_products_count'],
          'total_products_count',
          json,
        ),
        totalLowStockCount: JsonParse.asInt(
          json['total_low_stock_count'],
          'total_low_stock_count',
          json,
        ),
        totalValue: JsonParse.asDouble(
          json['total_value'],
          'total_value',
          json,
        ),
        srPhone: JsonParse.asString(json['sr_phone'], 'sr_phone', json),
      );
    } catch (e, st) {
      debugPrint(
        '🔥 Error while parsing DashboardSummary.fromJson: $e\njson: $json\n$st',
      );
      rethrow;
    }
  }
}
