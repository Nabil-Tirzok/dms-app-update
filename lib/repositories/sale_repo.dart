import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/sale_order_info.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:path_provider/path_provider.dart';

class SaleRepo {
  Future<ResponseList<SaleOrder>> fetchSaleOrders({
    required String token,
    required int offset,
    required int limit,
    String? state,
    String? orderName,
  }) async {
    final res = await ApiClient.get(
      Constants.saleOrderListEndPoint,
      queryParameters: {
        'offset': offset,
        'limit': limit,
        if (state != null && state.isNotEmpty) 'state': state,
        if (orderName != null && orderName.isNotEmpty) 'order_name': orderName,
      },
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    if (res.data != null && res.data['success'] == true) {
      final data = (res.data['data'] as List)
          .map((e) => e as Map<String, dynamic>)
          .toList();

      return ResponseList(
        items: data.map((e) => SaleOrder.fromJson(e)).toList(),
        totalCount: res.data['count'] as int? ?? 0,
      );
    }

    return ResponseList(items: [], totalCount: 0);
  }

  Future<ApiResult<File>> downloadSaleOrderPdf({
    required String token,
    required int orderId,
  }) async {
    try {
      final response = await ApiClient.get(
        Constants.saleOrderPdfEndPoint,
        queryParameters: {'order_id': orderId},
        options: Options(
          responseType: ResponseType.bytes,
          headers: {"Authorization": "Bearer $token"},
        ),
      );

      final bytes = response.data as List<int>;

      // filename from header if present
      final disposition = response.headers['content-disposition']?.first;

      String filename = 'order_$orderId.pdf';

      if (disposition != null && disposition.contains('filename=')) {
        filename = disposition.split('filename=').last.replaceAll('"', '');
      }

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$filename');

      await file.writeAsBytes(bytes);

      return ApiResult.success(
        file,
        statusCode: response.statusCode,
        message: "Downloaded successfully",
      );
    } on DioException {
      return ApiResult.failure('Something went wrong');
    } catch (e) {
      return ApiResult.failure('Download failed: ${e.toString()}');
    }
  }
}
