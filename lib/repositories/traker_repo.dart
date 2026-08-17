import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';

class TrackerRepo {
  Future<ApiResult<Map<String, dynamic>>> pushLocationBatch(
    Map<String, dynamic> locationData,
    String token,
  ) async {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.trackLocationEndPoint,
        data: jsonEncode(locationData),
        options: Options(
          headers: {
            'Content-Type': 'text/plain',
            'Authorization': 'Bearer $token',
          },
        ),
      ),
      parser: (json) => json,
    );
  }
}
