import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dms_app/main.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/pages/login/login_screen.dart';
import 'package:dms_app/providers/dashboard_provider.dart';
import 'package:dms_app/providers/dealer_dashboard_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/services/notification_scheduler_service.dart';
import 'package:dms_app/services/notification_service.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dms_app/providers/auth_provider.dart';

class AuthListenerWrapper extends ConsumerStatefulWidget {
  final Widget child;
  const AuthListenerWrapper({super.key, required this.child});

  @override
  ConsumerState<AuthListenerWrapper> createState() =>
      _AuthListenerWrapperState();
}

class _AuthListenerWrapperState extends ConsumerState<AuthListenerWrapper>
    with WidgetsBindingObserver {
  final Connectivity _connectivity = Connectivity();
  bool _notificationInitDone = false;
  bool _hasInitializedConnectivity = false;
  bool? _hasNetwork;
  bool _isAppResumed = true;
  bool _isVerifyingConnection = false;
  Duration _reconnectDelay = const Duration(seconds: 15);
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _reconnectTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _handleConnectivityChange,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Connectivity stream error: $error\n$stackTrace');
      },
    );
    unawaited(_checkConnectivity());
    _initNotifications();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySubscription?.cancel();
    _reconnectTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isAppResumed = true;
      unawaited(_checkConnectivity(refreshIfConnected: true));
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _isAppResumed = false;
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
    }
  }

  Future<void> _checkConnectivity({bool refreshIfConnected = false}) async {
    try {
      final results = await _connectivity.checkConnectivity();
      if (!mounted) return;

      final wasOnline = _hasNetwork;
      final isOnline = _isOnline(results);
      if (!_hasInitializedConnectivity) {
        _hasInitializedConnectivity = true;
        _hasNetwork = isOnline;
        if (isOnline) {
          if (ref.read(serverProvider).status == ServerStatus.connected) {
            if (refreshIfConnected) _refreshDashboards();
          } else {
            await _verifyServerConnection();
          }
        }
        return;
      }

      _handleConnectivityChange(results);
      if (refreshIfConnected &&
          isOnline &&
          wasOnline == true &&
          ref.read(serverProvider).status == ServerStatus.connected) {
        _refreshDashboards();
      }
    } catch (error, stackTrace) {
      debugPrint('Connectivity check failed: $error\n$stackTrace');
    }
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    if (!mounted) return;

    final wasOnline = _hasNetwork;
    final isOnline = _isOnline(results);
    _hasInitializedConnectivity = true;
    _hasNetwork = isOnline;

    if (!isOnline) {
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      final server = ref.read(serverProvider);
      if (server.baseUrl.isNotEmpty &&
          server.status != ServerStatus.disconnected) {
        unawaited(ref.read(serverProvider.notifier).markDisconnected());
      }
      return;
    }
    if (wasOnline == false) {
      _reconnectDelay = const Duration(seconds: 15);
    }

    if (ref.read(serverProvider).status != ServerStatus.connected) {
      unawaited(_verifyServerConnection());
    } else if (wasOnline != true) {
      _refreshDashboards();
    }
  }

  bool _isOnline(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<void> _verifyServerConnection() async {
    if (_isVerifyingConnection || ref.read(serverProvider).baseUrl.isEmpty) {
      return;
    }

    _isVerifyingConnection = true;
    try {
      await ref.read(serverProvider.notifier).verifyConnection();
      if (mounted &&
          ref.read(serverProvider).status == ServerStatus.disconnected) {
        _scheduleReconnectCheck();
      }
    } catch (error, stackTrace) {
      debugPrint('Server reconnect check failed: $error\n$stackTrace');
      _scheduleReconnectCheck();
    } finally {
      _isVerifyingConnection = false;
    }
  }

  void _scheduleReconnectCheck() {
    if (!_isAppResumed ||
        _hasNetwork == false ||
        _reconnectTimer != null ||
        ref.read(serverProvider).baseUrl.isEmpty) {
      return;
    }

    _reconnectTimer = Timer(_reconnectDelay, () {
      _reconnectTimer = null;
      if (!mounted || !_isAppResumed) return;

      unawaited(_verifyServerConnection());
      if (_reconnectDelay.inSeconds < 120) {
        _reconnectDelay = Duration(
          seconds: (_reconnectDelay.inSeconds * 2).clamp(15, 120),
        );
      }
    });
  }

  void _refreshDashboards() {
    if (!mounted) return;
    ref.invalidate(saleSummaryProvider);
    ref.invalidate(dealerDashboardProvider);
  }

  Future<void> _initNotifications() async {
    if (_notificationInitDone) return;
    _notificationInitDone = true;

    await NotificationService().init(NotificationTapRouter.handle);

    debugPrint('🔔 NotificationService initialized');
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ServerInfo>(serverProvider, (previous, next) {
      if (next.status == ServerStatus.disconnected) {
        _scheduleReconnectCheck();
        if (previous?.status != ServerStatus.disconnected) {
          _refreshDashboards();
        }
      } else if (next.status == ServerStatus.connected) {
        _reconnectTimer?.cancel();
        _reconnectTimer = null;
        _reconnectDelay = const Duration(seconds: 15);
        if (previous?.status != ServerStatus.connected) {
          _refreshDashboards();
        }
      }
    });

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
