import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/profile_info.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';

class SettingsRepo {
  Future<ApiResult<ProfileInfo>> getProfileInfo(String token) async {
    return ApiErrorHandler.handleResponse<ProfileInfo>(
      apiCall: () => ApiClient.get(
        Constants.fetchProfileEndPoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      ),
      parser: (json) => ProfileInfo.fromJson(json),
      dataKey: 'user',
    );
  }

  Future<ApiResult<Map<String, dynamic>>> updateProfile({
    String? name,
    String? imageFile,
    required String token,
  }) {
    final data = jsonEncode({
      if (name != null) 'name': name,
      if (imageFile != null) 'profile_image': imageFile,
    });
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.put(
        Constants.updateProfileEndPoint,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
        data: data,
      ),
      parser: (json) => json,
      dataKey: 'data',
    );
  }

  Future<ApiResult<Map<String, dynamic>>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String token,
  }) {
    final data = jsonEncode({
      'old_password': oldPassword,
      'new_password': newPassword,
    });
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.put(
        Constants.changePasswordEndPoint,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
        data: data,
      ),
      parser: (json) => json,
      dataKey: 'data',
    );
  }
}
