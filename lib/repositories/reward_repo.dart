import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/reward_info.dart';
import 'package:dms_app/models/reward_transfer_response.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';

class RewardRepo {
  Future<ApiResult<Map<String, dynamic>>> scanQrCode(
    String code,
    String token,
  ) async {
    return ApiErrorHandler.handleResponse<Map<String, dynamic>>(
      apiCall: () => ApiClient.post(
        Constants.mobileQrScannerEndPoint,
        options: Options(
          headers: {
            "Content-Type": "text/plain",
            "Authorization": "Bearer $token",
          },
        ),
        data: jsonEncode({"code": code}),
      ),
      parser: (json) => json,
      dataKey: 'data',
    );
  }

  Future<Response> fetchRewardPoints({
    int? limit,
    int? Offset,
    required String token,
  }) async {
    final res = await ApiClient.get(
      Constants.rewardPointListEndPoint,
      queryParameters: {
        if (limit != null) 'limit': limit.toString(),
        if (Offset != null) 'offset': Offset.toString(),
      },
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    return res;
  }

  Future<ResponseList<RewardInfo>> fetchRewardsTransfer({
    required String token,
    required int limit,
    required int offset,
  }) async {
    final res = await ApiClient.get(
      Constants.pointsTransferHistoryEndPoint,
      queryParameters: {'limit': limit.toString(), 'offset': offset.toString()},
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    if (res.data != null && res.data['success'] == true) {
      return ResponseList<RewardInfo>(
        items: (res.data['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map(RewardInfo.fromJson)
            .toList(),
        totalCount: res.data['count'] as int? ?? 0,
      );
    } else {
      return ResponseList<RewardInfo>(items: [], totalCount: 0);
    }
  }

  Future<ApiResult<RewardTransferResponse>> transferPoints({
    required int points,
    required String token,
  }) async {
    return ApiErrorHandler.handleResponse<RewardTransferResponse>(
      apiCall: () => ApiClient.post(
        Constants.rewardTransferEndPoint,
        options: Options(
          headers: {
            "Content-Type": "text/plain",
            "Authorization": "Bearer $token",
          },
        ),
        data: jsonEncode({"points": points}),
      ),
      parser: (json) => RewardTransferResponse.fromJson(json),
    );
  }
}
