import 'dart:convert';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/main.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/pages/attendance/attendance_selfie_capture_screen.dart';
import 'package:dms_app/pages/login/login_screen.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/repositories/traker_repo.dart';
import 'package:dms_app/services/location_service.dart';
import 'package:dms_app/utils/image_converter.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

class NotificationTapRouter {
  static String? _pendingPayload;

  static void handle(String? payload) async {
    if (payload == null) return;

    final authStatus = container.read(authProvider).status;

    if (authStatus == AuthStatus.authenticated) {
      _execute(payload);
    } else {
      _pendingPayload = payload;

      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  static void consumePendingAfterLogin() {
    if (_pendingPayload != null) {
      final payload = _pendingPayload;
      _pendingPayload = null;
      _execute(payload);
    }
  }

  static Future<void> _execute(String? payload) async {
    if (payload == null) return;

    try {
      debugPrint("Payload = $payload");

      final map = jsonDecode(payload);
      final series = map['series'];

      switch (series) {
        case 'attendanceSelfie':
          final XFile? file = await navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) => const AttendanceSelfieCameraPage(),
            ),
          );

          if (file == null) return;

          final auth = container.read(authProvider);

          final Position? position = await LocationService()
              .getCurrentPosition();

          if (position == null) return;

          final epochSeconds =
              position.timestamp.millisecondsSinceEpoch ~/ 1000;

          final response = await TrackerRepo().pushLocationBatch({
            epochSeconds.toString(): {
              'lat': position.latitude,
              'long': position.longitude,
              'image': await imageToBase64(file),
              'filename': file.name,
            },
          }, auth.token);

          final ctx = navigatorKey.currentContext;

          if (ctx != null && response.isSuccess) {
            final appText = AppLocalizations.of(ctx)!;

            CustomSnackBar.showSuccess(ctx, appText.reminderCheckIn);
          }

          break;
      }
    } catch (e) {
      debugPrint('Notification tap error: $e');
    }
  }
}
