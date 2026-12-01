import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/pages/settings/settings.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/dealer_dashboard_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/providers/settings_provider.dart';
import 'package:dms_app/repositories/reward_repo.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/phone_dialer_opener.dart';
import 'package:dms_app/utils/string_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_avatar.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/error_popup.dart';
import 'package:dms_app/widgets/offline_dashboard_notice.dart';
import 'package:dms_app/widgets/qr_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

class MechaDashboard extends ConsumerStatefulWidget {
  const MechaDashboard({super.key});

  @override
  ConsumerState<MechaDashboard> createState() => _DealerDashboardState();
}

class _DealerDashboardState extends ConsumerState<MechaDashboard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.invalidate(dealerDashboardProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final heightRatio = screenSize.height / Constants.baseScreenHeight;
    final widthRatio = screenSize.width / Constants.baseScreenWidth;
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final dashboardAsync = ref.watch(dealerDashboardProvider);
    final profileInfoAsync = ref.watch(profileInfoProvider);

    return dashboardAsync.when(
      loading: () => Center(child: ApiLoader(height: 400, width: 400)),
      error: (err, st) => Center(
        child: SizedBox(
          width: widthRatio * 350,
          height: heightRatio * 100,
          child: ErrorPopup(
            message: Text(appText.srDashboardDataLoadFailed),
            buttonText: Text(appText.srDashboardRetry),
            buttonTextColor: colorScheme.onPrimary,
            buttonColor: colorScheme.onTertiary,
            backgroundColor: colorScheme.errorContainer,
            onPressed: () {
              final _ = ref.refresh(dealerDashboardProvider);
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
            padding: const EdgeInsets.all(15),
          ),
        ),
      ),
      data: (dashboardData) {
        return Scaffold(
          backgroundColor: themeData.scaffoldBackgroundColor,
          appBar: profileInfoAsync.when(
            data: (data) {
              String imageUrl = data.data?.profileImage == null
                  ? ""
                  : ref.read(serverProvider).baseUrl! +
                        data.data!.profileImage!;

              return AppBar(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${getLocalizedGreeting(appText)}, ${data.data?.name ?? ref.read(authProvider).name ?? ""}',
                      style: textTheme.headlineMedium!.copyWith(
                        color: colorScheme.primary,
                        fontSize: 18,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      appText.dealerManageStoreAndRewards,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                backgroundColor: themeData.scaffoldBackgroundColor,
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          ScaleRoute(
                            page: Settings(shouldHaveBackButton: true),
                          ),
                        );
                      },
                      child: AuthenticatedUserAvatar(
                        avatarUrl: imageUrl,
                        token: ref.read(authProvider).token,
                        size: 45,
                      ),
                    ),
                  ),
                ],
              );
            },
            loading: () => AppBar(
              centerTitle: true,
              title: const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (error, stack) => AppBar(
              centerTitle: true,
              title: Text(appText.dealerProfile, style: textTheme.titleLarge),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(200),
                child: Column(
                  children: [
                    SizedBox(
                      height: 150,
                      width: 150,
                      child: Lottie.asset(
                        Constants.errorLoadingDataAnimation,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      appText.dealerFailedToLoadProfileInformation,
                      style: textTheme.bodyLarge!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
          body: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dashboardData.isOffline) const OfflineDashboardNotice(),
                Container(
                  width: double.infinity,
                  height: 180,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colorScheme.primary, colorScheme.tertiary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Decorative Background Icon (Coin/Star)
                      Positioned(
                        right: -30,
                        top: -30,
                        child: Icon(
                          Icons.stars_rounded,
                          size: 180,
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: Colors.white70,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  appText.dealerYourPoints,
                                  style: textTheme.titleMedium!.copyWith(
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // Animated Counter
                            if (dashboardData.summary?.totalPoints == null)
                              Text(
                                "-",
                                style: textTheme.displayMedium!.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  height: 1.0,
                                ),
                              )
                            else
                              TweenAnimationBuilder<double>(
                                tween: Tween(
                                  begin: 0,
                                  end: dashboardData.summary!.totalPoints!
                                      .toDouble(),
                                ),
                                duration: const Duration(milliseconds: 1500),
                                curve: Curves.easeOutExpo,
                                builder: (context, animatedValue, child) {
                                  final formattedAmount = animatedValue
                                      .toInt()
                                      .toString()
                                      .replaceAllMapped(
                                        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                                        (Match m) => '${m[1]},',
                                      );
                                  return Text(
                                    formattedAmount,
                                    style: textTheme.displayMedium!.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      height: 1.0,
                                    ),
                                  );
                                },
                              ),
                            const SizedBox(height: 8),
                            Text(
                              appText.dealerTapToViewRewards,
                              style: textTheme.bodySmall!.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 50),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        colorScheme.primaryContainer,
                        colorScheme.primary,
                        colorScheme.tertiaryFixed,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                        color: Colors.black.withAlpha((0.08 * 255).round()),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.card_giftcard_outlined,
                            size: 26,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              appText.earnRewardsOnEveryScan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// Description
                      Text(
                        appText.scanQrToEarnPoints,
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withAlpha((0.85 * 255).round()),
                          height: 1.4,
                        ),
                      ),

                      const SizedBox(height: 16),

                      /// Button
                      SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () async {
                            final result = await Navigator.push<String>(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const QRScannerScreen(),
                              ),
                            );

                            if (result == null) {
                              return;
                            }

                            CustomSnackBar.showSuccess(
                              context,
                              "Code $result scanned successfully!",
                            );

                            if (!context.mounted) return;
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );

                            try {
                              ApiResult<Map<String, dynamic>> apiResult =
                                  await RewardRepo().scanQrCode(
                                    result,
                                    ref.read(authProvider).token,
                                  );
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                              if (context.mounted) {
                                if (apiResult.isSuccess) {
                                  CustomSnackBar.showSuccess(
                                    context,
                                    "Code $result verified successfully!",
                                  );
                                } else {
                                  CustomSnackBar.showError(
                                    context,
                                    apiResult.errorMessage ??
                                        "Failed to verify code",
                                  );
                                }
                              }
                              ref.invalidate(dealerDashboardProvider);
                            } catch (e) {
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                              if (context.mounted) {
                                CustomSnackBar.showError(
                                  context,
                                  "Failed to verify code",
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.white,
                            foregroundColor: colorScheme.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                          ),
                          child: Text(
                            appText.scanNow,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Spacer(),

                GestureDetector(
                  onTap: () {
                    openDialer(dashboardData.summary?.srPhone ?? "0000");
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.phone_outlined, color: colorScheme.secondary),
                      SizedBox(width: 5),
                      Text(
                        appText.dealerCallSrNow,
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 15),
              ],
            ),
          ),
        );
      },
    );
  }
}
