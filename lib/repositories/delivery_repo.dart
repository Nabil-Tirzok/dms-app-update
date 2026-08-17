import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/delivery_state_info.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';

class DeliveryRepo {
  Future<ResponseList<Picking>> fetchDeliveries({
    required String token,
    required int offset,
    required int limit,
    String? orderId,
    String? status,
  }) async {
    final res = await ApiClient.get(
      Constants.deliveryListEndPoint,
      queryParameters: {
        'offset': offset,
        'limit': limit,
        if (orderId != null && orderId.isNotEmpty) 'reference': orderId,
        if (status != null && status.isNotEmpty) 'status': status,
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

  Future<ApiResult<Map<String, dynamic>>> deliveryValidate({
    required String token,
    required DeliveryStateInfo deliveryStateInfo,
  }) async {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.deliveryValidateEndPoint,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
        data: jsonEncode(deliveryStateInfo.toDeliveryCreateJson()),
      ),
      parser: (json) => json,
      dataKey: 'data',
    );
  }
}
