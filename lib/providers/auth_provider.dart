import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthNotifier extends StateNotifier<AuthInfo> {
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;
  final String _key = Constants.storageAuthPrefKey;

  AuthNotifier() : super(AuthInfo.initial()) {
    initialize();
  }

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);

      if (jsonString != null) {
        final Map<String, dynamic> json = jsonDecode(jsonString);
        final localData = AuthInfo.fromJson(json);

        state = localData;

        if (state.status == AuthStatus.authenticated &&
            state.token.isNotEmpty) {
          await _verifyAndRefreshToken();
        }
      }
    } catch (e, stackTrace) {
      state = AuthInfo.initial();
      debugPrint('Auth initialization error : $e');
      debugPrint('$stackTrace');
    } finally {
      _isInitialized = true;
      state = state;
    }
  }

  Future<void> _verifyAndRefreshToken() async {
    try {
      debugPrint("🔄 Verifying session with backend...");

      final response = await ApiClient.get(
        Constants.checkAuthEndPoint,
        options: Options(headers: {'Authorization': 'Bearer ${state.token}'}),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        final newAvatarUrl = data['avatar_url'];
        final userData = data['user'];

        final Map<String, dynamic> newDataForState = {
          ...state.toJson(),
          'user': userData,
          'avatar_url': newAvatarUrl,
          'message': 'Session Validated',
        };

        final updatedAuthInfo = AuthInfo.fromJson(newDataForState);
        state = updatedAuthInfo;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_key, jsonEncode(updatedAuthInfo.toJson()));

        debugPrint("✅ Auth Verified. Avatar updated to: $newAvatarUrl");
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        debugPrint("❌ Token expired or invalid. Logging out.");
        await logout();
      } else {
        debugPrint(
          "⚠️ Network error checking auth. Keeping local state for offline usage.",
        );
      }
    } catch (e) {
      debugPrint("❌ Error verifying token: $e");
    }
  }

  Future<void> login(String email, String password) async {
    try {
      final formData = FormData.fromMap({
        'username': email,
        'password': password,
      });

      final response = await ApiClient.post(
        '/api/login',
        data: formData,
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        final authInfo = AuthInfo.fromJson(response.data);

        state = authInfo;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_key, jsonEncode(state.toJson()));
      } else {
        throw Exception('Login failed: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['message'] ?? e.message ?? 'Network error occurred';

      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        message: errorMessage,
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        message: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      clearAuthData();
      if (state.status == AuthStatus.authenticated && state.token.isNotEmpty) {
        await ApiClient.post(
          Constants.logOutEndPoint,
          options: Options(headers: {'Authorization': 'Bearer ${state.token}'}),
        );
      }
    } catch (e) {
      debugPrint("Logout error (ignoring): $e");
    }
  }

  Future<void> clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    state = AuthInfo.initial();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthInfo>((ref) {
  return AuthNotifier();
});
