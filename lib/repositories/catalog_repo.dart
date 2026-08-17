import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/catalog_info.dart';
import 'package:dms_app/utils/constants.dart';

class CatalogRepo {
  Future<List<CatalogInfo>> fetchCatalogs(String token) async {
    final res = await ApiClient.get(
      Constants.productCatalogEndPoint,
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    List<CatalogInfo> catalogs = (res.data['data'] as List)
        .map((json) => CatalogInfo.fromJson(json))
        .toList();

    return catalogs;
  }
}
