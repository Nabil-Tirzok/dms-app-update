import 'package:dms_app/utils/json_parse.dart';
import 'package:flutter/material.dart';

enum RewardRequestState {
  pending(
    "pending",
    "Pending",
    "Transfer to Lavisho",
    Color(0xFFC13E07),
    Icons.pending_actions_outlined,
  ),
  approved(
    "approved",
    "Earned",
    "Parts Purchase Reward",
    Color(0xFF4DBF7D),
    Icons.add_circle_rounded,
  ),
  rejected(
    "rejected",
    "Rejected",
    "Trasfer Failed",
    Color(0xFFB91C1D),
    Icons.block_flipped,
  ),
  paid(
    "paid",
    "Paid",
    "Lavisho Power Cashout",
    Color(0xFF1976D2),
    Icons.account_balance_wallet,
  );

  final String value;
  final String displayValue;
  final String message;
  final Color color;
  final IconData iconData;

  const RewardRequestState(
    this.value,
    this.displayValue,
    this.message,
    this.color,
    this.iconData,
  );

  static RewardRequestState? fromValue(String? value) {
    final v = value?.toLowerCase();
    return RewardRequestState.values
        .where((e) => e.value == v)
        .cast<RewardRequestState?>()
        .firstOrNull;
  }
}

class RewardInfo {
  final int? id;
  final double? points;
  final RewardRequestState? state;
  final String? paidBy;
  final DateTime? requestDate;
  final DateTime? paidDate;

  RewardInfo({
    this.id,
    this.points,
    this.state,
    this.paidBy,
    this.requestDate,
    this.paidDate,
  });

  factory RewardInfo.fromJson(Map<String, dynamic> json) {
    try {
      return RewardInfo(
        id: JsonParse.asInt(json['id'], 'id', json),
        points: JsonParse.asDouble(json['points'], 'points', json),
        state: RewardRequestState.fromValue(
          JsonParse.asString(json['state'], 'state', json),
        ),
        paidBy: JsonParse.asString(json['paid_by'], 'paid_by', json),
        requestDate: JsonParse.asDateTime(
          json['request_date'],
          'request_date',
          json,
        ),
        paidDate: JsonParse.asDateTime(json['paid_date'], 'paid_date', json),
      );
    } catch (e, st) {
      debugPrint(
        '🔥 Error while parsing RewardRequest.fromJson: $e\njson: $json\n$st',
      );
      rethrow;
    }
  }
}
