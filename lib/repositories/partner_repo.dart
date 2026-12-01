import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/database/local_order_database.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';

class PartnerRepo {
  Future<ApiResult> savePartner(
    Map<String, dynamic> payload,
    String token,
  ) async {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.distributorCreateEndPoint,
        data: jsonEncode(payload),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
      ),
      parser: (json) => json,
    );
  }

  Future<ResponseList<PartnerDetailedInfo>> fetchDistributors({
    required String token,
    int? offset,
    int? limit,
    String? name,
    String? appRole,
    bool? withMechanic,
    bool? isDue,
    String? cacheScope,
    bool preferCache = false,
  }) async {
    final serverKey = cacheScope ?? ApiClient.dio.options.baseUrl;
    if (preferCache) {
      final page = await LocalOrderDatabase.instance.getPartners(
        serverKey: serverKey,
        offset: offset ?? 0,
        limit: limit ?? 10,
        name: name,
        appRole: appRole,
        isDue: isDue,
        withMechanic: withMechanic,
      );
      return ResponseList(items: page.items, totalCount: page.totalCount);
    }

    try {
      final res = await ApiClient.get(
        Constants.distributorList,
        queryParameters: {
          if (offset != null) 'offset': offset,
          if (limit != null) 'limit': limit,
          if (name != null && name.isNotEmpty) 'name': name,
          if (appRole != null && appRole.isNotEmpty) 'app_role': appRole,
          if (withMechanic != null) 'with_mechanic': withMechanic,
          if (isDue == true) 'is_due': isDue,
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (res.data['success'] == true) {
        final data = (res.data['data'] as List)
            .map((e) => e as Map<String, dynamic>)
            .toList();
        final partners = data
            .map((e) => PartnerDetailedInfo.fromJson(e))
            .toList();

        await LocalOrderDatabase.instance.cachePartners(serverKey, partners);
        return ResponseList(
          items: partners,
          totalCount: res.data['count'] as int? ?? 0,
        );
      }

      return ResponseList(items: [], totalCount: 0);
    } on DioException catch (error) {
      if (!ApiClient.isConnectionFailure(error)) rethrow;

      final page = await LocalOrderDatabase.instance.getPartners(
        serverKey: serverKey,
        offset: offset ?? 0,
        limit: limit ?? 10,
        name: name,
        appRole: appRole,
        isDue: isDue,
        withMechanic: withMechanic,
      );
      return ResponseList(items: page.items, totalCount: page.totalCount);
    }
  }
}
