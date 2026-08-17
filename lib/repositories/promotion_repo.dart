import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/promotion.dart';
import 'package:dms_app/utils/constants.dart';

class PromotionRepo {
  Future<PromotionData> fetchPromotions({
    required String token,
    int? offset,
    int? limit,
    String? targetPartner,
    String? status,
  }) async {
    final res = await ApiClient.get(
      Constants.promotionListEndPoint,
      queryParameters: {
        if (offset != null) 'offset': offset,
        if (limit != null) 'limit': limit,
        if (targetPartner != null && targetPartner.isNotEmpty)
          'target_partner': targetPartner,
        if (status != null && status.isNotEmpty) 'status': status,
      },
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    if (res.statusCode != 200 ||
        res.data['success'] != true ||
        res.data['data'] == null) {
      return PromotionData(
        promotions: [],
        summary: PromotionSummary(active: 0, upcoming: 0),
        totalCount: 0,
      );
    }

    final promotions =
        (res.data['data'] as List?)
            ?.map((e) => Promotion.fromJson(e))
            .toList() ??
        [];
    final summary = res.data['summary'] != null
        ? PromotionSummary.fromJson(res.data['summary'])
        : PromotionSummary(active: 0, upcoming: 0);

    return PromotionData(
      promotions: promotions,
      summary: summary,
      totalCount: res.data['count'] is int
          ? res.data['count']
          : int.tryParse(res.data['count']?.toString() ?? '0') ?? 0,
    );
  }
}
