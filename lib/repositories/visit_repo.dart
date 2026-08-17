import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/visit_end_response.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/models/visit_purpose.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/api_exception.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:flutter/material.dart';

class VisitRepo {
  Future<ApiResult<List<VisitPurpose>>> fetchVisitPurposes(String token) async {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.get(
        Constants.visitPlanPurposeEndPoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      ),
      parser: (json) {
        if (json["data"] is List) {
          final list = (json["data"] as List)
              .whereType<Map<String, dynamic>>()
              .map(VisitPurpose.fromJson)
              .toList();

          list.sort((a, b) => (a.id ?? 999999).compareTo(b.id ?? 999999));

          return list;
        }

        throw ApiException("Invalid response format for visit purposes");
      },
    );
  }

  Future<VisitSummary> fetchVisitSummary(String token) async {
    final res = await ApiClient.get(
      Constants.vistPlanListEndPoint,
      queryParameters: {'limit': '1', "dashboard": 'true'},
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    if (res.data != null && res.data['success'] == true) {
      return VisitSummary.fromJson(res.data['summary']);
    }

    throw ApiException(
      res.data?['message'] ?? "Failed to load dashboard summary",
    );
  }

  Future<ResponseList<Visit>> fetchVisitList({
    required String token,
    DateTime? visitDate,
    String? status,
    int? limit,
    int? offset,
  }) async {
    final queryParams = {
      if (limit != null) 'limit': limit.toString(),
      if (offset != null) 'offset': offset.toString(),
      if (visitDate != null)
        'visit_date': IntlUtils.formatHumanReadableTimeFromString(
          visitDate,
          Constants.yyyyMmDdDateFormat,
        ),
      if (status != null) 'status': status,
    };

    final res = await ApiClient.get(
      Constants.vistPlanListEndPoint,
      queryParameters: queryParams,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    if (res.data != null &&
        res.data['success'] == true &&
        res.data['data'] != null &&
        res.data['data'] is List) {
      return ResponseList<Visit>(
        items: (res.data['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map(Visit.fromJson)
            .toList(),
        totalCount: res.data['count'] as int? ?? 0,
      );
    }

    return ResponseList<Visit>(items: [], totalCount: 0);
  }

  Future<Response> createVisit({
    required VisitTargetType visitTargetType,
    int? partnerId,
    String? partnerType,
    int? districtId,
    int? postcodeId,
    required DateTime visitDate,
    required TimeOfDay expectedTime,
    required List<int> visitPurpose,
    required String priority,
    required String notes,
    required String token,
  }) async {
    final json = {
      "visit_type": visitTargetType.value,
      if (partnerId != null) "partner_id": partnerId,
      if (partnerType != null) "partner_type": partnerType,
      if (districtId != null) "district_id": districtId,
      if (postcodeId != null) "postcode_id": postcodeId,
      "visit_date": IntlUtils.formatHumanReadableTimeFromString(
        visitDate,
        Constants.yyyyMmDdDateFormat,
      ),
      "expected_time": (expectedTime.hour + (expectedTime.minute / 60))
          .toStringAsFixed(2),
      "visit_purpose": visitPurpose,
      "priority": priority.toLowerCase(),
      "notes": notes,
    };
    final encodedJson = jsonEncode(json);

    final res = await ApiClient.post(
      Constants.vistCreateEndPoint,
      data: encodedJson,
      options: Options(
        headers: {
          "Authorization": "Bearer $token",
          "Content-type": "text/plain",
        },
      ),
    );

    return res;
  }

  Future<ApiResult<Map<String, dynamic>>> startVisit(
    int id,
    String token,
  ) async {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.vistStartEndPoint,
        data: jsonEncode({"plan_id": id}),
        options: Options(
          headers: {
            'Content-Type': 'text/plain',
            'Authorization': 'Bearer $token',
          },
        ),
      ),
      parser: (json) => json,
      dataKey: 'data',
    );
  }

  Future<ApiResult<VisitEndResponse>> endVisit(
    int id,
    String token,
    String? notes,
  ) async {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.vistEndEndPoint,
        data: jsonEncode({"plan_id": id, "notes": notes}),
        options: Options(
          headers: {
            'Content-Type': 'text/plain',
            'Authorization': 'Bearer $token',
          },
        ),
      ),
      parser: (json) => VisitEndResponse.fromJson(json),
      dataKey: 'data',
    );
  }

  Future<ApiResult<Map<String, dynamic>>> checkIn({
    required int id,
    required String token,
    required String imageData,
    required String imageName,
    required double latitude,
    required double longitude,
    String? notes,
    String? shopName,
  }) async {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.visitCheckInEndPoint,
        data: jsonEncode({
          "plan_id": id,
          "shop_image": imageData,
          "shop_image_name": imageName,
          "sr_lat": latitude,
          "sr_long": longitude,
          if (notes != null) "notes": notes,
          if (shopName != null) "shop_name": shopName,
        }),
        options: Options(
          headers: {
            'Content-Type': 'text/plain',
            'Authorization': 'Bearer $token',
          },
        ),
      ),
      parser: (json) => json,
      dataKey: 'data',
    );
  }
}
