import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/models/return_state_info.dart';
import 'package:dms_app/models/return_summary_info.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';

class ReturnRepo {
  Future<ResponseList<Picking>> fetchReturns({
    required String token,
    int? offset,
    int? limit,
    String? reference,
    String? status,
  }) async {
    final res = await ApiClient.get(
      Constants.deliveryListEndPoint,
      queryParameters: {
        if (offset != null) 'offset': offset,
        if (limit != null) 'limit': limit,
        if (reference != null && reference.isNotEmpty) 'reference': reference,
        if (status != null && status.isNotEmpty) 'status': status,
        'delivery_type': 'incoming',
      },
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
    final data = res.data['data'];
    if (res.statusCode != 200 ||
        res.data['success'] != true ||
        data == null ||
        data is! List ||
        data.isEmpty) {
      return ResponseList<Picking>(items: [], totalCount: 0);
    }
    return ResponseList<Picking>(
      items: data.map((e) => Picking.fromJson(e)).toList(),
      totalCount: res.data['count'] as int? ?? 0,
    );
  }

  Future<ApiResult<ReturnSummaryInfo>> fetchReturnSummary({
    required String token,
  }) async {
    return ApiErrorHandler.handleResponse<ReturnSummaryInfo>(
      apiCall: () => ApiClient.get(
        Constants.returnSummaryEndPoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      ),
      parser: ReturnSummaryInfo.fromJson,
      dataKey: 'data',
    );
  }

  Future<ApiResult<Map<String, dynamic>>> createReturn(
    ReturnCreateInfo returnInfo,
    String token,
  ) async {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.returnCreateEndPoint,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
        data: jsonEncode(returnInfo.toJson()),
      ),
      parser: (json) => json,
      dataKey: 'data',
    );
  }
}
