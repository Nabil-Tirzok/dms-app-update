import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/sale_summary.dart';
import 'package:dms_app/utils/constants.dart';

class DashboardRepo {
  Future<SaleSummary> fetchSaleSummary(String token) async {
    final res = await ApiClient.get(
      Constants.dashboardSummaryEndPoint,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    return SaleSummary.fromJson(res.data["data"]);
  }
}
