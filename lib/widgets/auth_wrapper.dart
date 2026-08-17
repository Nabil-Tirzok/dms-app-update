import 'package:dms_app/main.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/pages/login/login_screen.dart';
import 'package:dms_app/services/notification_scheduler_service.dart';
import 'package:dms_app/services/notification_service.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dms_app/providers/auth_provider.dart';

class AuthListenerWrapper extends ConsumerStatefulWidget {
  final Widget child;
  const AuthListenerWrapper({super.key, required this.child});

  @override
  ConsumerState<AuthListenerWrapper> createState() =>
      _AuthListenerWrapperState();
}

class _AuthListenerWrapperState extends ConsumerState<AuthListenerWrapper> {
  bool _notificationInitDone = false;

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    if (_notificationInitDone) return;
    _notificationInitDone = true;

    await NotificationService().init(NotificationTapRouter.handle);

    debugPrint('🔔 NotificationService initialized');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthInfo>(authProvider, (previous, next) {
      if (previous?.status == AuthStatus.authenticated &&
          next.status == AuthStatus.unauthenticated) {
        debugPrint("⚠️ Session expired. Redirecting to Login...");

        navigatorKey.currentState?.pushAndRemoveUntil(
          ScaleRoute(page: const LoginScreen()),
          (route) => false,
        );
      }
    });

    return widget.child;
  }
}
