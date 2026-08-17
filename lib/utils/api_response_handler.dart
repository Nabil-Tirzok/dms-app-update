import 'dart:convert';
import 'package:dio/dio.dart';

// ============================================
// 1. API Result Wrapper
// ============================================
class ApiResult<T> {
  final T? data;
  final String? errorMessage;
  final String? successMessage;
  final int? statusCode;
  final bool isSuccess;
  final int totalCount;

  ApiResult._({
    this.data,
    this.errorMessage,
    this.successMessage,
    this.statusCode,
    required this.isSuccess,
    this.totalCount = 0,
  });

  factory ApiResult.success(
    T data, {
    int? statusCode,
    String? message,
    int? totalCount,
  }) {
    return ApiResult._(
      data: data,
      isSuccess: true,
      totalCount: totalCount ?? 0,
      statusCode: statusCode,
      successMessage: message,
    );
  }

  factory ApiResult.failure(String error, {int? statusCode}) {
    return ApiResult._(
      errorMessage: error,
      statusCode: statusCode,
      isSuccess: false,
    );
  }

  // Check if specific status code
  bool isStatusCode(int code) => statusCode == code;

  // Common status checks
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isServerError => statusCode != null && statusCode! >= 500;
}

// ============================================
// 2. Generic API Error Handler
// ============================================
class ApiErrorHandler {
  /// Handle API response and convert to model
  ///
  /// The API response should have this structure:
  /// ```json
  /// {
  ///   "success": true,
  ///   "message": "Success message",
  ///   "data": { ... }
  /// }
  /// ```
  ///
  /// Usage:
  /// ```dart
  /// final result = await ApiErrorHandler.handleResponse<MyModel>(
  ///   apiCall: () => dio.post('/endpoint', data: data),
  ///   parser: (json) => MyModel.fromJson(json),
  /// );
  /// ```
  static Future<ApiResult<T>> handleResponse<T>({
    required Future<Response> Function() apiCall,
    required T Function(Map<String, dynamic> json) parser,
    String? dataKey,
  }) async {
    try {
      final response = await apiCall();
      return _parseResponse<T>(response, parser, dataKey);
    } on DioException catch (e) {
      return _handleDioException<T>(e);
    } catch (e) {
      return ApiResult.failure('Unexpected error: ${e.toString()}');
    }
  }

  static ApiResult<T> _parseResponse<T>(
    Response response,
    T Function(Map<String, dynamic> json) parser,
    String? dataKey,
  ) {
    try {
      final responseData = response.data;

      if (responseData == null) {
        return ApiResult.failure(
          'Empty response from server',
          statusCode: response.statusCode,
        );
      }

      Map<String, dynamic> jsonData;

      if (responseData is Map<String, dynamic>) {
        jsonData = responseData;
      } else if (responseData is String) {
        try {
          final decoded = jsonDecode(responseData);
          if (decoded is Map<String, dynamic>) {
            jsonData = decoded;
          } else {
            return ApiResult.failure(
              responseData,
              statusCode: response.statusCode,
            );
          }
        } catch (e) {
          return ApiResult.failure(
            responseData,
            statusCode: response.statusCode,
          );
        }
      } else {
        return ApiResult.failure(
          'Unexpected response format: ${responseData.runtimeType}',
          statusCode: response.statusCode,
        );
      }

      final success = jsonData['success'] as bool?;
      final message = jsonData['message'] as String?;

      if (success == false) {
        return ApiResult.failure(
          message ?? 'Request failed',
          statusCode: response.statusCode,
        );
      }

      // If caller didn't supply a dataKey, treat the entire jsonData as the model input.
      if (dataKey == null) {
        try {
          final model = parser(jsonData);
          return ApiResult.success(
            model,
            statusCode: response.statusCode,
            message: message,
          );
        } catch (parseError) {
          return ApiResult.failure(
            'Failed to parse response: ${parseError.toString()}',
            statusCode: response.statusCode,
          );
        }
      }

      // Otherwise, extract the provided dataKey
      final data = jsonData[dataKey];

      if (data == null) {
        // Backwards-compatible: return empty map cast to T when key missing
        return ApiResult.success(
          <String, dynamic>{} as T,
          statusCode: response.statusCode,
          message: message,
        );
      }

      if (data is! Map<String, dynamic>) {
        return ApiResult.failure(
          '$dataKey field is not a valid object (found ${data.runtimeType})',
          statusCode: response.statusCode,
        );
      }

      try {
        final model = parser(data);
        return ApiResult.success(
          model,
          statusCode: response.statusCode,
          message: message,
        );
      } catch (parseError) {
        return ApiResult.failure(
          'Failed to parse response: ${parseError.toString()}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return ApiResult.failure(
        'Error processing response',
        statusCode: response.statusCode,
      );
    }
  }

  /// Handle DioException
  static ApiResult<T> _handleDioException<T>(DioException e) {
    String errorMessage;
    int? statusCode = e.response?.statusCode;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        errorMessage = 'Connection timeout. Please check your internet.';
        break;

      case DioExceptionType.sendTimeout:
        errorMessage = 'Request timeout. Please try again.';
        break;

      case DioExceptionType.receiveTimeout:
        errorMessage = 'Server response timeout. Please try again.';
        break;

      case DioExceptionType.badResponse:
        errorMessage = _extractResponseError(e.response);
        break;

      case DioExceptionType.cancel:
        errorMessage = 'Request was cancelled.';
        break;

      case DioExceptionType.connectionError:
        errorMessage = 'No internet connection. Please check your network.';
        break;

      case DioExceptionType.badCertificate:
        errorMessage = 'Security certificate error.';
        break;

      case DioExceptionType.unknown:
      default:
        errorMessage = e.message ?? 'An unknown error occurred.';
        break;
    }

    return ApiResult.failure(errorMessage, statusCode: statusCode);
  }

  /// Extract error message from response
  static String _extractResponseError(Response? response) {
    if (response == null) {
      return 'Server error occurred';
    }

    try {
      final data = response.data;

      // If response data is a Map
      if (data is Map<String, dynamic>) {
        final errorMsg = _extractErrorMessage(data);
        if (errorMsg != null) return errorMsg;
      }

      // If response data is a String
      if (data is String && data.isNotEmpty) {
        // Try to decode if it's JSON
        try {
          final decoded = jsonDecode(data);
          if (decoded is Map<String, dynamic>) {
            final errorMsg = _extractErrorMessage(decoded);
            if (errorMsg != null) return errorMsg;
          }
        } catch (_) {
          // Not JSON, return as is
          return data;
        }
        return data;
      }

      // Fallback to status message
      return response.statusMessage ?? 'Error ${response.statusCode}';
    } catch (e) {
      return 'Error ${response.statusCode}';
    }
  }

  /// Extract error message from JSON data
  static String? _extractErrorMessage(Map<String, dynamic> data) {
    // Check common error message fields
    final possibleKeys = [
      'message',
      'error',
      'errorMessage',
      'detail',
      'details',
      'msg',
      'description',
    ];

    for (final key in possibleKeys) {
      if (data.containsKey(key) && data[key] != null) {
        final value = data[key];
        if (value is String && value.isNotEmpty) {
          return value;
        }
        if (value is Map || value is List) {
          return value.toString();
        }
      }
    }

    return null;
  }

  static Future<ApiResult<T>> handleBinaryResponse<T>({
    required Future<Response<List<int>>> Function() apiCall,
    required Future<T> Function(Response<List<int>> response) parser,
  }) async {
    try {
      final response = await apiCall();

      if (response.statusCode == null ||
          response.statusCode! < 200 ||
          response.statusCode! >= 300) {
        return ApiResult.failure(
          response.statusMessage ?? 'Download failed',
          statusCode: response.statusCode,
        );
      }

      final model = await parser(response);

      return ApiResult.success(model, statusCode: response.statusCode);
    } on DioException catch (e) {
      return _handleDioException<T>(e);
    } catch (e) {
      return ApiResult.failure('Unexpected error: ${e.toString()}');
    }
  }
}
