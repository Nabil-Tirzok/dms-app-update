import 'package:dms_app/utils/json_parse.dart';

class RewardTransferResponse {
  final bool? success;
  final String? message;
  final int? userPoints;
  final int? pointTransfer;

  RewardTransferResponse({
    required this.success,
    required this.message,
    required this.userPoints,
    required this.pointTransfer,
  });

  factory RewardTransferResponse.fromJson(Map<String, dynamic> json) {
    return RewardTransferResponse(
      success: JsonParse.asBool(json['success'], 'success', json),
      message: JsonParse.asString(json['message'], 'message', json),
      userPoints: JsonParse.asInt(json['user_points'], 'user_points', json),
      pointTransfer: JsonParse.asInt(
        json['point_transfer'],
        'point_transfer',
        json,
      ),
    );
  }
}
