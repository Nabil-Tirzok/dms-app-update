import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/order_create_response.dart';
import 'package:dms_app/models/order_info.dart';
import 'package:dms_app/models/product_info.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';

class ProductRepo {
  Future<ResponseList<ProductInfo>> fetchProducts({
    required String token,
    int? categoryId,
    int? partnerId,
    int? offset,
    int? limit,
  }) async {
    final queryParams = <String, dynamic>{
      if (categoryId != null) 'category_id': categoryId.toString(),
      if (partnerId != null) 'partner_id': partnerId.toString(),
      if (offset != null) 'offset': offset.toString(),
      if (limit != null) 'limit': limit.toString(),
    };

    final uri = Uri.parse(
      Constants.productEndPoint,
    ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    final res = await ApiClient.get(
      uri.toString(),
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    if (res.data['success'] != true) {
      return ResponseList<ProductInfo>(items: [], totalCount: 0);
    }

    List<ProductInfo> products = (res.data['data'] as List)
        .map((json) => ProductInfo.fromJson(json))
        .toList();

    return ResponseList<ProductInfo>(
      items: products,
      totalCount: res.data['count'] as int? ?? 0,
    );
  }

  Future<ApiResult<OrderCreateResponse>> createOrder({
    required String token,
    required OrderInfo orderInfo,
  }) async {
    final Map<String, dynamic> orderData = {
      'customer_id': orderInfo.partnerId,
      'sale_type': orderInfo.saleType!.name,
      'payment_type': orderInfo.paymentType,
      'delivery_date': IntlUtils.formatDeliveryDate(orderInfo.deliveryDate),
      'order_lines': orderInfo.products.values
          .map(
            (product) => {
              "product_id": product.id,
              "product_uom_qty": product.orderAmount,
              if (product.retailerPrice != null)
                "retailer_price": product.retailerPrice,
            },
          )
          .toList(),
      if (orderInfo.saleType != null &&
          orderInfo.saleType == SaleType.secondary)
        'seller_partner_id': orderInfo.sellerPartnerId,
    };

    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.post(
        Constants.createOrderEndPoint,
        data: jsonEncode(orderData),
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
      ),
      parser: (json) => OrderCreateResponse.fromJson(json),
      dataKey: 'data',
    );
  }
}
