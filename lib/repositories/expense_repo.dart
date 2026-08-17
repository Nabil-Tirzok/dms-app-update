import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/expense_info.dart';
import 'package:dms_app/models/expense_summary.dart';
import 'package:dms_app/models/expense_type.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/image_converter.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:image_picker/image_picker.dart';

class ExpenseRepo {
  Future<ApiResult<List<ExpenseItem>>> getExpenses({
    required String token,
    required int limit,
    required int offset,
    String? state,
  }) async {
    return ApiErrorHandler.handleResponse<List<ExpenseItem>>(
      apiCall: () => ApiClient.get(
        Constants.getExpenseListEndPoint,
        options: Options(
          headers: {
            "Content-Type": "text/plain",
            "Authorization": "Bearer $token",
          },
        ),
        queryParameters: {
          if (state != null && state.isNotEmpty) 'state': state,
          'limit': limit,
          'offset': offset,
        },
      ),
      parser: (json) => ExpenseItem.fromList(json['expenses']),
    );
  }

  Future<ApiResult<ExpenseSummary>> getExpenseSummary({
    required String token,
  }) async {
    return ApiErrorHandler.handleResponse<ExpenseSummary>(
      apiCall: () => ApiClient.get(
        Constants.expenseSummaryEndPoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      ),
      parser: ExpenseSummary.fromJson,
      dataKey: 'data',
    );
  }

  Future<ApiResult<List<ExpenseType>>> getExpenseTypes({
    required String token,
  }) async {
    return ApiErrorHandler.handleResponse<List<ExpenseType>>(
      apiCall: () => ApiClient.get(
        Constants.getExpenseTypesEndPoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      ),
      parser: (json) => ExpenseType.fromList(json['expense_types']),
    );
  }

  Future<ApiResult<Map<String, dynamic>>> addNewExpense({
    required String token,
    required String expenseName,
    required int expenseType,
    required double expenseAmount,
    required DateTime expenseDate,
    required String expenseDescription,
    required XFile expenseEvidence,
  }) async {
    Map<String, dynamic> data = {
      "product_id": expenseType,
      "unit_amount": expenseAmount,
      "date": IntlUtils.formatDeliveryDate(expenseDate),
      "name": expenseName,
      "description": expenseDescription,
      "attachments": [
        {
          "filename": expenseEvidence.name,
          "file_data": await imageToBase64(expenseEvidence),
        },
      ],
    };
    return ApiErrorHandler.handleResponse<Map<String, dynamic>>(
      apiCall: () => ApiClient.post(
        Constants.createExpenseEndPoint,
        options: Options(
          headers: {
            "Authorization": "Bearer $token",
            "Content-Type": "text/plain",
          },
        ),
        data: jsonEncode(data),
      ),
      parser: (json) => json,
    );
  }
}
