import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/product_stock.dart';
import 'package:dms_app/models/stock_filter.dart';
import 'package:dms_app/pages/partner_inventory/partner_inventory.dart';
import 'package:dms_app/pages/settings/settings.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/dealer_dashboard_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/providers/settings_provider.dart';
import 'package:dms_app/repositories/reward_repo.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/box_cart.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/phone_dialer_opener.dart';
import 'package:dms_app/utils/string_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_avatar.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/error_popup.dart';
import 'package:dms_app/widgets/offline_dashboard_notice.dart';
import 'package:dms_app/widgets/qr_scanner_screen.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

class DealerDashboard extends ConsumerStatefulWidget {
  const DealerDashboard({super.key});

  @override
  ConsumerState<DealerDashboard> createState() => _DealerDashboardState();
}

class _DealerDashboardState extends ConsumerState<DealerDashboard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.invalidate(dealerDashboardProvider);
    });
  }

  void _navigateToInventory() {
    Navigator.push(context, ScaleRoute(page: PartnerInventory()));
  }

  void _navigateToLowInventory() {
    final current = ref.read(dealerStockFilterProvider);
    ref.read(dealerStockFilterProvider.notifier).state = StockFilter(
      limit: current.limit,
      status: StockStatus.low.value,
    );
    Navigator.push(context, ScaleRoute(page: PartnerInventory()));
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
        final lowStockCount = dashboardData.summary?.totalLowStockCount ?? 0;
        return Scaffold(
          backgroundColor: themeData.scaffoldBackgroundColor,
          appBar: profileInfoAsync.when(
            data: (data) {
              String imageUrl = data.data?.profileImage == null
                  ? ""
                  : ref.read(serverProvider).baseUrl + data.data!.profileImage!;

              return AppBar(
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${getLocalizedGreeting(appText)}, ${data.data?.name ?? ref.read(authProvider).name ?? "---"}',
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
          body: SafeArea(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (dashboardData.isOffline) const OfflineDashboardNotice(),
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            bgColor: colorScheme.surface,
                            label: Text(
                              appText.dealerUpdatedToday,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.secondaryFixedDim,
                              ),
                            ),
                            title: Text(
                              appText.dealerInventoryValue,
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.tertiaryFixed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            amountValue: dashboardData.summary?.totalValue,
                            amountValueColor: colorScheme.primary,
                            valuePrefix: "৳ ",
                            delay: 0.0,
                            colorScheme: colorScheme,
                            textTheme: textTheme,
                          ),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: _buildSummaryCard(
                            bgColor: colorScheme.tertiaryFixedDim,
                            label: Text(
                              appText.dealerTapToViewRewards,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.tertiaryFixed,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            title: Text(
                              appText.dealerYourPoints,
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            valueSuffix: " ${appText.dealerPoints}",
                            amountValue:
                                dashboardData.summary?.totalPoints
                                    ?.toDouble() ??
                                0,
                            amountValueColor: colorScheme.primary,
                            delay: 0.0,
                            colorScheme: colorScheme,
                            textTheme: textTheme,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 25),

                    _buildBoxCard(
                      lowStockCount: lowStockCount,
                      colorScheme: colorScheme,
                      appText: appText,
                    ),

                    SizedBox(height: 15),
                    Text(
                      appText.dealerCurrentInventory,
                      style: textTheme.bodyLarge!.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: 15),

                    _buildInventoryCard(
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      inventories: dashboardData.stocks,
                    ),
                    SizedBox(height: 10),
                    AppButton(
                      label: appText.dealerViewAllInventory,
                      onPressed: _navigateToInventory,
                      bgColor: colorScheme.primary,
                      borderRadius: BorderRadius.circular(25),
                    ),

                    SizedBox(height: 15),
                    Text(
                      appText.dealerLowStockAlerts,
                      style: textTheme.bodyLarge!.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    SizedBox(height: 15),

                    _lowStockAlerts(
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      inventories: dashboardData.lowStocks,
                      appText: appText,
                    ),
                    SizedBox(height: 10),

                    GestureDetector(
                      onTap: _navigateToLowInventory,
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          appText.dealerSeeAllAlerts,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.tertiaryFixed,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 15),

                    GestureDetector(
                      onTap: () {
                        openDialer(dashboardData.summary?.srPhone ?? "0000");
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            color: colorScheme.secondary,
                          ),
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
            ),
          ),
        );
      },
    );
  }

  Widget _lowStockAlerts({
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required List<ProductStock> inventories,
    required AppLocalizations appText,
  }) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: inventories.length,
      itemBuilder: (context, index) {
        final inventory = inventories[index];

        return Container(
          decoration: BoxDecoration(
            color: inventory.status?.color.withAlpha((.1 * 255).round()),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              width: 1,
              color:
                  inventory.status?.color.withAlpha((.2 * 255).round()) ??
                  colorScheme.primary,
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RoundedCachedImage(
                imageUrl: inventory.imageUrl ?? "",
                width: 50,
                height: 50,
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Flexible(
                      child: Text(
                        inventory.productName ?? "-",
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          "${appText.dealerStockLabel}:",
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          inventory.qtyOnHand?.toStringAsFixed(0) ?? "-",
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // const SizedBox(width: 10),

              // Align(
              //   alignment: Alignment.center,
              //   child: ConstrainedBox(
              //     constraints: const BoxConstraints(
              //       minWidth: 80,
              //       maxWidth: 140,
              //     ),
              //     child: SizedBox(
              //       height: 36,
              //       width: 120,
              //       child: AppButton(
              //         label: appText.orderNow,
              //         onPressed: () {},
              //         bgColor: colorScheme.onTertiary,
              //         borderRadius: BorderRadius.circular(25),
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 10),
    );
  }

  Widget _buildInventoryCard({
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required List<ProductStock> inventories,
  }) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        ProductStock inventory = inventories[index];
        return Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              width: 1,
              color: colorScheme.secondaryFixedDim.withAlpha(
                (.2 * 255).round(),
              ),
            ),
          ),
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              RoundedCachedImage(
                imageUrl: inventory.imageUrl ?? "",
                width: 50,
                height: 50,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      inventory.productName ?? "-",
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                      softWrap: false,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          "Stock:",
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                        SizedBox(width: 5),
                        Text(
                          inventory.qtyOnHand?.toStringAsFixed(0) ?? "-",
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                        SizedBox(width: 13),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 8,
                          ),
                          decoration: BoxDecoration(
                            color: inventory.status?.color.withAlpha(
                              (.1 * 255).round(),
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            inventory.status!.displayValue,
                            style: textTheme.bodySmall!.copyWith(
                              color: inventory.status!.color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemCount: inventories.length,
    );
  }

  Widget _buildBoxCard({
    required int lowStockCount,
    required ColorScheme colorScheme,
    required AppLocalizations appText,
  }) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _navigateToInventory,
            child: BoxCart(
              outlined: false,
              height: 120,
              icon: Icon(
                Icons.inventory_2_outlined,
                size: 30,
                color: colorScheme.primary,
              ),
              label: appText.dealerAllStock,
              labelColor: colorScheme.primary,
              bgColor: colorScheme.secondary.withAlpha((.2 * 255).round()),
            ),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: () async {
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
                builder: (context) =>
                    const Center(child: CircularProgressIndicator()),
              );

              try {
                ApiResult<Map<String, dynamic>> apiResult = await RewardRepo()
                    .scanQrCode(result, ref.read(authProvider).token);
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
                      apiResult.errorMessage ?? "Failed to verify code",
                    );
                  }
                }
                ref.invalidate(dealerDashboardProvider);
              } catch (e) {
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
                if (context.mounted) {
                  CustomSnackBar.showError(context, "Failed to verify code");
                }
              }
            },
            child: BoxCart(
              outlined: false,
              height: 120,
              icon: Icon(
                Icons.qr_code_scanner,
                size: 30,
                color: colorScheme.primary,
              ),
              label: appText.dealerScanReward,
              bgColor: colorScheme.secondary.withAlpha((.3 * 255).round()),
            ),
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: _navigateToLowInventory,
            child: BoxCart(
              outlined: false,
              height: 120,
              icon: Icon(
                Icons.error_outline,
                size: 30,
                color: Colors.red.shade700,
              ),
              label: appText.dealerLowStock,
              labelColor: Colors.red.shade700,
              bgColor: Colors.red.shade700.withAlpha((.1 * 255).round()),

              alertInfo: (lowStockCount < 1)
                  ? SizedBox.shrink()
                  : CircleAvatar(
                      radius: 15,
                      backgroundColor: colorScheme.primary,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: Colors.red.shade900,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "$lowStockCount",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required Color bgColor,
    required Text label,
    required Text title,
    required double? amountValue,
    required Color amountValueColor,
    required double delay,
    String? valuePrefix = "",
    String? valueSuffix = "",
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Interval(delay, 1.0, curve: Curves.easeOutCubic),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.06 * 255).round()),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              const SizedBox(height: 12),
              if (amountValue == null)
                Text(
                  "-",
                  style: textTheme.titleLarge!.copyWith(
                    color: amountValueColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                )
              else
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: amountValue),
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
                      "$valuePrefix$formattedAmount$valueSuffix",
                      style: textTheme.titleLarge!.copyWith(
                        color: amountValueColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    );
                  },
                ),
              const SizedBox(height: 12),
              label,
            ],
          ),
        ),
      ),
    );
  }
}
