import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/attendance_info.dart';
import 'package:dms_app/models/attendance_summary.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';

class AttendanceRepo {
  Future<AttendanceInfo> checkAttendanceToday(String token) async {
    final res = await ApiClient.get(
      Constants.latestAttendanceEndPoint,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
    if (res.statusCode == 200 &&
        res.data["success"] == true &&
        res.data['data'] != null) {
      return AttendanceInfo.fromJson(res.data['data']);
    }
    return AttendanceInfo.initial();
  }

  Future<ApiResult<AttendanceInfo>> checkInOrOut(
    String token,
    double lat,
    double long,
    String fileName,
    String base64Image,
  ) async {
    final json = {
      "latitude": lat.toString(),
      "longitude": long.toString(),
      'image': base64Image,
      'filename': fileName,
    };

    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.attendanceCheckInOutEndPoint,
        data: jsonEncode(json),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
      ),
      parser: (json) => AttendanceInfo.fromJson(json['attendance']),
    );
  }

  Future<ResponseList<AttendanceInfo>> attendanceList({
    required String token,
    int? limit,
    int? offset,
    String? startDate,
    String? endDate,
  }) async {
    final queryParams = <String, dynamic>{
      if (limit != null) 'limit': limit.toString(),
      if (offset != null) 'offset': offset.toString(),
      if (startDate != null) 'start_date': startDate.toString(),
      if (endDate != null) 'end_date': endDate.toString(),
    };

    final uri = Uri.parse(
      Constants.attenanceListEndPoint,
    ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    final res = await ApiClient.get(
      uri.toString(),
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    final data = res.data['data'];

    if (res.statusCode != 200 ||
        res.data['success'] != true ||
        data == null ||
        data is! List ||
        data.isEmpty) {
      return ResponseList<AttendanceInfo>(items: [], totalCount: 0);
    }

    return ResponseList<AttendanceInfo>(
      items: (data).map((json) => AttendanceInfo.fromJson(json)).toList(),
      totalCount: res.data['count'] as int? ?? 0,
    );
  }

  Future<AttendanceSummary> fetchSummary({
    required String token,
    required String startDate,
    required String endDate,
  }) async {
    final res = await ApiClient.get(
      '${Constants.attendanceSummaryEndPoint}?start_date=$startDate&end_date=$endDate',
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
    return AttendanceSummary.fromJson(res.data["summary"]);
  }
}
