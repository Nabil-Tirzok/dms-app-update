import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/utils/api_exception.dart';
import 'package:dms_app/utils/constants.dart';

class DealerDashboardRepo {
  Future<Response<dynamic>> getDashboardSummary({
    required String token,
    String? categoryId,
    String? status,
    int? limit,
    int? offset,
    bool? dashboard,
  }) async {
    try {
      final res = await ApiClient.get(
        Constants.dealerDashBoardSummaryEndPoint,
        queryParameters: {
          if (dashboard != null) 'dashboard': dashboard.toString(),
          if (limit != null && limit > 0) 'limit': limit.toString(),
          if (offset != null && offset > 0) 'offset': offset.toString(),
          if (categoryId != null && categoryId.isNotEmpty)
            'category_id': categoryId,
          if (status != null && status.isNotEmpty) 'status': status,
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (res.data != null && res.data['success'] == true) {
        return res;
      }

      throw ApiException(
        res.data?['message'] ?? "Failed to load dashboard summary",
      );
    } on DioException catch (e) {
      if (ApiClient.isConnectionFailure(e)) rethrow;

      final responseData = e.response?.data;

      if (responseData is Map<String, dynamic>) {
        throw ApiException(
          responseData['message'] ?? "Failed to load dashboard summary",
        );
      }

      throw ApiException("Network error. Please try again.");
    }
  }
}
