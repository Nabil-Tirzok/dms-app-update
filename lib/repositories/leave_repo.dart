import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/leave_request_model.dart';
import 'package:dms_app/models/leave_types.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';

class LeaveRepo {
  Future<ApiResult<List<LeaveTypeModel>>> getLeaveTypes({
    required String token,
  }) async {
    return ApiErrorHandler.handleResponse<List<LeaveTypeModel>>(
      apiCall: () => ApiClient.get(
        Constants.leaveTypeEndPoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      ),
      parser: (json) => LeaveTypeModel.fromList(json["leave_types"]),
    );
  }

  Future<ApiResult<List<LeaveRequestModel>>> getLeaves({
    required String token,
    required int limit,
    required int offset,
    String? state,
  }) async {
    return ApiErrorHandler.handleResponse<List<LeaveRequestModel>>(
      apiCall: () => ApiClient.get(
        Constants.getLeaveListEndPoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
        queryParameters: {
          if (state != null && state.isNotEmpty) 'status': state,
          'limit': limit,
          'offset': offset,
        },
      ),
      parser: (json) => LeaveRequestModel.fromList(json["leaves"]),
    );
  }

  Future<ApiResult<Map<String, dynamic>>> addLeave({
    required String token,
    required int holidayStatusId,
    required DateTime dateFrom,
    DateTime? dateTo,
    bool? requestUnitHalf,
    String? requestDateFromPeriod,
    required String name,
    required String description,
  }) async {
    Map<String, dynamic> data = {
      "holiday_status_id": holidayStatusId,
      "date_from": IntlUtils.formatHumanReadableTimeFromString(
        dateFrom,
        Constants.yyyyMmDdDateFormat,
      ),
      if (dateTo != null)
        "date_to": IntlUtils.formatHumanReadableTimeFromString(
          dateTo,
          Constants.yyyyMmDdDateFormat,
        ),
      if (requestUnitHalf != null && requestUnitHalf != false)
        "request_unit_half": true,
      if (requestDateFromPeriod != null)
        "request_date_from_period": requestDateFromPeriod,
      "name": name,
      "description": description,
    };
    ApiResult<Map<String, dynamic>> response =
        await ApiErrorHandler.handleResponse(
          apiCall: () => ApiClient.post(
            Constants.leaveCreateEndPoint,
            options: Options(
              headers: {
                "Authorization": "Bearer $token",
                "Content-Type": "text/plain",
              },
            ),
            data: jsonEncode(data),
          ),
          parser: (json) => json,
        );

    return response;
  }

  Future<ApiResult<Map<String, dynamic>>> deleteLeave(
    int id,
    String token,
  ) async {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.leaveDeleteEndPoint,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
        data: jsonEncode({"leave_id": id}),
      ),
      parser: (json) => json,
    );
  }
}
