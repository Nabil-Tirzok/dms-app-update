import 'package:dms_app/utils/json_parse.dart';

class ReturnSummaryInfo {
  final int? totalDeliveries;
  final int? pendingDeliveries;
  final int? pendingDistributorCount;
  final int? doneDeliveries;

  ReturnSummaryInfo({
    this.totalDeliveries,
    this.pendingDeliveries,
    this.pendingDistributorCount,
    this.doneDeliveries,
  });

  factory ReturnSummaryInfo.fromJson(Map<String, dynamic> json) {
    return ReturnSummaryInfo(
      totalDeliveries: JsonParse.asInt(
        json['total_deliveries'],
        'total_deliveries',
        json,
      ),
      pendingDeliveries: JsonParse.asInt(
        json['pending_deliveries'],
        'pending_deliveries',
        json,
      ),
      pendingDistributorCount: JsonParse.asInt(
        json['pending_distributor_count'],
        'pending_distributor_count',
        json,
      ),
      doneDeliveries: JsonParse.asInt(
        json['done_deliveries'],
        'done_deliveries',
        json,
      ),
    );
  }
}
