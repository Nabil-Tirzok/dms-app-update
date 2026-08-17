import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServerNotifier extends StateNotifier<ServerInfo> {
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  final String _key = Constants.storageServerPrefKey;

  ServerNotifier() : super(ServerInfo.initial()) {
    initialize();
  }

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final jsonString = prefs.getString(_key);

      if (jsonString == null) {
        state = ServerInfo.initial();
        return;
      }

      final Map<String, dynamic> json = jsonDecode(jsonString);

      final serverInfo = ServerInfo.fromStorage(json);

      state = serverInfo;

      if (serverInfo.baseUrl != null && serverInfo.baseUrl!.isNotEmpty) {
        await verifyConnection();
      }
    } catch (e, stackTrace) {
      debugPrint('Server initialization error: $e');

      state = ServerInfo.initial();
    } finally {
      _isInitialized = true;
      state = state;
    }
  }

  Future<bool> connect({required String baseUrl}) async {
    try {
      baseUrl = baseUrl.trim().toLowerCase();
      state = state.copyWith(baseUrl: baseUrl, status: ServerStatus.checking);

      ApiClient.setBaseUrl(state.baseUrl!);

      final response = await ApiClient.get(
        Constants.serverConnectionCheckEndPoint,
        queryParameters: {'company_id': 1},
      );

      if (response.statusCode != 200) {
        return false;
      }

      state = ServerInfo.fromJson(
        response.data['data'],
        baseUrl: baseUrl,
        status: ServerStatus.connected,
      );

      await _persist();
      return true;
    } catch (e) {
      state = state.copyWith(status: ServerStatus.disconnected);

      return false;
    }
  }

  Future<bool> testConnection({required String baseUrl}) async {
    baseUrl = baseUrl.trim().toLowerCase();
    state = state.copyWith(testStatus: ServerStatus.checking, testUrl: baseUrl);
    try {
      final dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      final response = await dio.get(
        Constants.serverConnectionCheckEndPoint,
        queryParameters: {'company_id': 1},
        // options: Options(headers: {"X-TZK-DB": "tirzok_dms_v2"}),
      );
      if (response.statusCode == 200) {
        ServerInfo updatedInfo = ServerInfo.fromTestJson(
          response.data['data'],
          baseUrl: state.baseUrl,
          status: state.status,
          testBaseUrl: baseUrl,
          testStatus: ServerStatus.connected,
        );
        state = updatedInfo;
        return true;
      } else {
        state = state.copyWith(testStatus: ServerStatus.disconnected);
        return false;
      }
    } catch (e) {
      state = state.copyWith(testStatus: ServerStatus.disconnected);
      return false;
    }
  }

  Future<void> verifyConnection() async {
    if (state.baseUrl == null || state.baseUrl!.isEmpty) {
      state = state.copyWith(status: ServerStatus.notConfigured);
      return;
    }

    try {
      state = state.copyWith(status: ServerStatus.checking);

      ApiClient.setBaseUrl(state.baseUrl);

      final response = await ApiClient.get(
        Constants.serverConnectionCheckEndPoint,
        queryParameters: {'company_id': 1},
      );

      if (response.statusCode == 200) {
        state = state.copyWith(status: ServerStatus.connected);

        await _persist();
      } else {
        state = state.copyWith(status: ServerStatus.disconnected);
      }
    } catch (e) {
      state = state.copyWith(status: ServerStatus.disconnected);
    }
  }

  Future<void> setConnection(ServerInfo serverInfo) async {
    state = serverInfo;

    await _persist();
  }

  Future<void> saveTestConnection() async {
    ServerInfo updatedInfo = state.copyWith(
      baseUrl: state.testUrl,
      status: state.testStatus,
      companyName: state.testCompanyName,
      logoUrl: state.testLogoUrl,
    );
    state = updatedInfo;
    ApiClient.setBaseUrl(state.baseUrl);

    await _persist();
  }

  Future<void> markDisconnected() async {
    state = state.copyWith(status: ServerStatus.disconnected);
  }

  Future<void> clearServer() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_key);

    state = ServerInfo.initial();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_key, jsonEncode(state.toStorageJson()));
  }
}

final serverProvider = StateNotifierProvider<ServerNotifier, ServerInfo>((ref) {
  return ServerNotifier();
});
