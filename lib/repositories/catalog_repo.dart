import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/database/local_order_database.dart';
import 'package:dms_app/models/catalog_info.dart';
import 'package:dms_app/utils/constants.dart';

class CatalogRepo {
  Future<List<CatalogInfo>> fetchCatalogs(
    String token, {
    String? cacheScope,
    bool preferCache = false,
  }) async {
    final serverKey = cacheScope ?? ApiClient.dio.options.baseUrl;
    if (preferCache) {
      return LocalOrderDatabase.instance.getCatalogs(serverKey);
    }

    try {
      final res = await ApiClient.get(
        Constants.productCatalogEndPoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final catalogs = (res.data['data'] as List)
          .map((json) => CatalogInfo.fromJson(json))
          .toList();
      await LocalOrderDatabase.instance.cacheCatalogs(serverKey, catalogs);

      return catalogs;
    } on DioException catch (error) {
      if (!ApiClient.isConnectionFailure(error)) rethrow;
      return LocalOrderDatabase.instance.getCatalogs(serverKey);
    }
  }
}
