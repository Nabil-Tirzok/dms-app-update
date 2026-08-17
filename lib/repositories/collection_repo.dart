import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/payment_journal.dart';
import 'package:dms_app/utils/api_exception.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';

class CollectionRepo {
  Future<Response<dynamic>> fetchInvoices({
    required String token,
    required int offset,
    required int limit,
    String? paymentMethod,
    String? customerId,
    String? reference,
  }) {
    return ApiClient.get(
      Constants.invoiceListEndPoint,
      queryParameters: {
        'offset': offset,
        'limit': limit,
        if (paymentMethod != null && paymentMethod.isNotEmpty)
          'payment_journal_id': paymentMethod,
        if (customerId != null && customerId.isNotEmpty)
          'customer_id': customerId,
        if (reference != null && reference.isNotEmpty) 'reference': reference,
      },
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }

  Future<dynamic> registerPayment(
    String token,
    Map<String, dynamic> paymentInfoJson,
  ) async {
    final jsonData = jsonEncode(paymentInfoJson);

    try {
      final res = await ApiClient.post(
        Constants.registerPaymentEndPoint,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
        data: jsonData,
      );

      // 2xx success
      if (res.data != null && res.data['success'] == true) {
        return res.data;
      }

      // Edge case: 2xx but success=false
      throw ApiException(res.data?['message'] ?? "Failed to register payment");
    } on DioException catch (e) {
      // 🔥 This is where 4xx / 5xx land
      final responseData = e.response?.data;

      if (responseData is Map<String, dynamic>) {
        throw ApiException(
          responseData['message'] ?? "Failed to register payment",
        );
      }

      // No response body (timeout, no internet, CORS, etc.)
      throw ApiException("Network error. Please try again.");
    }
  }

  Future<ApiResult<List<PaymentJournal>>> fetchPaymentJournals({
    required String token,
  }) {
    return ApiErrorHandler.handleResponse(
      apiCall: () => ApiClient.get(
        Constants.paymentJournalEndPoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      ),
      parser: (json) {
        final list = (json['data'] as List)
            .whereType<Map<String, dynamic>>()
            .map(PaymentJournal.fromJson)
            .toList();

        list.sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));

        return list;
      },
    );
  }
}
