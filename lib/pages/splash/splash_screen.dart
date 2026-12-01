import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/pages/applayout/main_applayout.dart';
import 'package:dms_app/pages/connection/set_connection.dart';
import 'package:dms_app/pages/language/language_select_screen.dart';
import 'package:dms_app/pages/login/login_screen.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/language_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/services/upgrade_service.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final combinedInitProvider = Provider<bool>((ref) {
  final langInit = ref.watch(
    languageProvider.notifier.select((n) => n.isInitialized),
  );
  final authInit = ref.watch(
    authProvider.notifier.select((n) => n.isInitialized),
  );
  final serverInit = ref.watch(
    serverProvider.notifier.select((n) => n.isInitialized),
  );
  return langInit && authInit && serverInit;
});

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  bool _navigationTriggered = false;
  bool _listenerSetUp = false;

  bool _isBlockedByUpgrade = false;
  bool _versionCheckCompleted = false;

  @override
  void initState() {
    super.initState();

    // 1. Start the upgrade check with a safety timeout
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      bool blocked = false;
      try {
        blocked = await UpgradeService.checkVersion(context).timeout(
          const Duration(seconds: 3),
          onTimeout: () {
            debugPrint("⚠️ Upgrade version check timed out. Proceeding...");
            return false;
          },
        );
      } catch (e) {
        debugPrint("⚠️ Upgrade version check failed: $e. Proceeding...");
        blocked = false;
      }

      if (mounted) {
        setState(() {
          _isBlockedByUpgrade = blocked;
          _versionCheckCompleted = true;
        });

        // Trigger navigation if data initialized while we were waiting
        final isDataReady = ref.read(combinedInitProvider);
        if (isDataReady && !_isBlockedByUpgrade && !_navigationTriggered) {
          _navigationTriggered = true;
          _handleNavigation();
        }
      }
    });

    // Premium entrance animation for the brand logo
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeIn));

    // Glow background animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _glowAnimation = CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeOutSine,
    );

    _logoController.forward();
    _glowController.forward();

    // 2. TRUE Fallback Timeout (The Emergency Escape Hatch)
    // If we are still stuck here after 5 seconds, FORCE navigation
    // unless we are explicitly blocked by an upgrade wall.
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && !_navigationTriggered) {
        if (!_isBlockedByUpgrade) {
          debugPrint(
            "⏰ Splash absolute fallback timeout reached. Forcing navigation.",
          );
          _navigationTriggered = true;
          _handleNavigation();
        }
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _handleNavigation() {
    final languageType = ref.read(languageProvider);
    final authInfo = ref.read(authProvider);

    if (languageType == AppLanguageType.none) {
      Navigator.of(
        context,
      ).pushReplacement(FadeRoute(page: const LanguageSelectScreen()));
      return;
    }

    final serverSettings = ref.read(serverProvider);

    final isAuthenticated = authInfo.status == AuthStatus.authenticated;
    if (!isAuthenticated && serverSettings.status != ServerStatus.connected) {
      Navigator.of(
        context,
      ).pushReplacement(FadeRoute(page: const ServerConnect()));
      return;
    }

    final route = isAuthenticated
        ? FadeRoute(page: const MainApplayout())
        : FadeRoute(page: const LoginScreen());

    Navigator.of(context).pushReplacement(route);
  }

  @override
  Widget build(BuildContext context) {
    if (!_listenerSetUp) {
      _listenerSetUp = true;
      ref.listen<bool>(combinedInitProvider, (_, isReady) {
        if (isReady && mounted && !_navigationTriggered) {
          // Only hold back navigation if the version check finished AND explicitly blocked us
          if (_versionCheckCompleted && _isBlockedByUpgrade) {
            return;
          }
          _navigationTriggered = true;
          _handleNavigation();
        }
      });
    }

    final Size screenSize = MediaQuery.of(context).size;
    final heightRatio = screenSize.height / Constants.baseScreenHeight;
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;

    return Scaffold(
      body: SafeArea(
        child: Container(
          color: colorScheme.primary,
          alignment: Alignment.center,
          child: Column(
            children: [
              Column(
                children: [
                  SizedBox(height: heightRatio * 280),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedBuilder(
                        animation: _glowAnimation,
                        builder: (context, child) {
                          return Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.transparent,
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.secondary.withAlpha(
                                    (_glowAnimation.value * 0.4 * 255).round(),
                                  ),
                                  blurRadius: 24.0 * _glowAnimation.value,
                                  spreadRadius: 4.0 * _glowAnimation.value,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: ScaleTransition(
                          scale: _scaleAnimation,
                          child: SizedBox(
                            width: 120,
                            height: 120,
                            child: Image.asset(
                              Constants.companyImageIcon,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: heightRatio * 40),
                  _buildGlowText(
                    "Tirzok DMS",
                    textTheme.headlineLarge!,
                    colorScheme.onPrimary,
                  ),
                  SizedBox(height: heightRatio * 10),
                  Text(
                    "Smart Distribution. Faster Sales",
                    style: textTheme.bodyLarge,
                  ),
                ],
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Text(
                  "Powered by Tirzok Private Limited",
                  style: textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlowText(String text, TextStyle style, Color textColor) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        final value = _glowAnimation.value;
        final blur = 16.0 * value;
        final opacity = 0.6 * value;

        return Stack(
          alignment: Alignment.center,
          children: [
            Text(
              text,
              style: style.copyWith(
                color: Colors.transparent,
                shadows: [
                  Shadow(
                    blurRadius: blur,
                    color: textColor.withAlpha((opacity * 255).round()),
                    offset: Offset.zero,
                  ),
                  if (value > 0.3)
                    Shadow(
                      blurRadius: blur * 0.5,
                      color: textColor.withAlpha((opacity * 255).round()),
                      offset: Offset.zero,
                    ),
                ],
              ),
            ),
            Text(text, style: style.copyWith(color: textColor)),
          ],
        );
      },
    );
  }
}
