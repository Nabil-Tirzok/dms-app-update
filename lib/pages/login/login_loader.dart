import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/pages/applayout/main_applayout.dart';
import 'package:dms_app/pages/login/login_screen.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/services/notification_service.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/widgets/error_popup.dart';
import 'package:dms_app/widgets/glowy_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

class LoginLoader extends ConsumerStatefulWidget {
  const LoginLoader({super.key});

  @override
  ConsumerState<LoginLoader> createState() => _LoginLoaderState();
}

class _LoginLoaderState extends ConsumerState<LoginLoader> {
  @override
  void initState() {
    super.initState();

    // Check if role is already set when widget first builds
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authInfo = ref.read(authProvider);

      if (authInfo.appRole != null) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          _navigateToMain();
        });
      }
    });
  }

  Widget _buildRoleList(
    UserRole? selectedRole,
    Color selectedColor,
    Color borderColor,
    Color shadowColor,
    TextStyle selectedTextStyle,
    TextStyle textStyle,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: UserRole.values.map((role) {
          final bool sel = role == selectedRole;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GlowyChip(
              label: role.loaderName,
              isSelected: sel,
              selectedColor: selectedColor,
              borderColor: borderColor,
              shadowColor: shadowColor,
              selectedTextStyle: selectedTextStyle,
              textStyle: textStyle,
            ),
          );
        }).toList(),
      ),
    );
  }

  void _navigateToMain() {
    final authInfo = ref.read(authProvider);

    if (!mounted || authInfo.appRole == null) return;

    Navigator.of(
      context,
    ).pushReplacement(FadeRoute(page: const MainApplayout()));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        NotificationTapRouter.consumePendingAfterLogin();
      } catch (e, st) {
        debugPrint('consumePendingAfterLogin error: $e\n$st');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final heightRatio = screenSize.height / Constants.baseScreenHeight;
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;

    final authInfo = ref.watch(authProvider);

    if (authInfo.appRole == null) {
      return const SizedBox();
    }

    // Listen for role changes and navigate (for cases where role changes after build)
    ref.listen<AuthInfo>(authProvider, (prev, next) {
      if (next.appRole != null && (prev == null || prev.appRole == null)) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) {
            _navigateToMain();
          }
        });
      }
    });

    return Container(
      color: themeData.scaffoldBackgroundColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(height: heightRatio * 180),
          Lottie.asset(Constants.loadingSandClock, height: 150),
          SizedBox(height: heightRatio * 30),
          Text(
            "Checking User Role...",
            style: textTheme.headlineMedium!.copyWith(
              color: colorScheme.primaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: heightRatio * 12),
          Text(
            "Please wait, verifying your access",
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.tertiaryFixed,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: heightRatio * 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildRoleList(
              authInfo.appRole,
              colorScheme.tertiaryFixedDim,
              colorScheme.onTertiaryFixedVariant,
              colorScheme.secondary,
              textTheme.bodyMedium!.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
              textTheme.bodyMedium!.copyWith(
                color: colorScheme.tertiaryFixed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Spacer(),
          if (authInfo.appRole == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: ErrorPopup(
                message: const Text("Unable to verify user role"),
                buttonText: const Text("Retry"),
                buttonTextColor: colorScheme.onPrimary,
                buttonColor: colorScheme.onTertiary,
                backgroundColor: colorScheme.errorContainer,
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pushReplacement(FadeRoute(page: const LoginScreen()));
                },
                icon: CircleAvatar(
                  radius: 20,
                  backgroundColor: colorScheme.error.withAlpha(
                    (0.15 * 255).round(),
                  ),
                  child: Icon(
                    Icons.warning_amber_sharp,
                    color: colorScheme.error,
                    size: 25,
                  ),
                ),
                iconGap: 8,
                padding: const EdgeInsets.all(10),
              ),
            ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
