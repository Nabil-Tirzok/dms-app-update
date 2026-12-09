import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/product_stock.dart';
import 'package:dms_app/models/sale_summary.dart';
import 'package:dms_app/models/stock_filter.dart';
import 'package:dms_app/pages/attendance/daily_attendance.dart';
import 'package:dms_app/pages/collection/collection_list.dart';
import 'package:dms_app/pages/damage/return_home.dart';
import 'package:dms_app/pages/dashboard/summary_widget.dart';
import 'package:dms_app/pages/dashboard/visit_plan.dart';
import 'package:dms_app/pages/vistiplan/nearby_stores.dart';
import 'package:dms_app/pages/delivery/delivery_list.dart';
import 'package:dms_app/pages/expense/expense_home.dart';
import 'package:dms_app/pages/leave/leave_home.dart';
import 'package:dms_app/pages/order/secondary_dealer_list.dart';
import 'package:dms_app/pages/order/select_partner.dart';
import 'package:dms_app/pages/order/sync_center.dart';
import 'package:dms_app/pages/partner_create/partner_create.dart';
import 'package:dms_app/pages/partner_inventory/sr_stock_list.dart';
import 'package:dms_app/pages/promotions/promotion_list.dart';
import 'package:dms_app/pages/settings/settings.dart';
import 'package:dms_app/pages/vistiplan/visit_home.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/dashboard_provider.dart';
import 'package:dms_app/providers/delivery_provider.dart';
import 'package:dms_app/providers/partnerlist_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/providers/settings_provider.dart';
import 'package:dms_app/providers/stock_provider.dart';
import 'package:dms_app/providers/visit_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/box_cart.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/string_utils.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_avatar.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/bar_chart.dart';
import 'package:dms_app/widgets/error_popup.dart';
import 'package:dms_app/widgets/offline_dashboard_notice.dart';
import 'package:dms_app/widgets/reload.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';

class SrDashboard extends ConsumerStatefulWidget {
  const SrDashboard({super.key});

  @override
  ConsumerState<SrDashboard> createState() => _SrDashboardState();
}

class _SrDashboardState extends ConsumerState<SrDashboard> {
  List<BarChartData> salesToBarData(List<DailySale>? sales) {
    if (sales == null) return [];
    return sales.map((sale) {
      return BarChartData(
        label: barChartSummaryDayShort(sale.date!),
        value: sale.amount!,
        valueLabel: sale.amount == 0
            ? null
            : barChartSummaryCompactAmount(sale.amount!),
      );
    }).toList();
  }

  int highestSaleIndex(List<DailySale> sales) {
    int maxIndex = 0;
    double maxValue = -1;

    for (int i = 0; i < sales.length; i++) {
      final amount = sales[i].amount ?? 0;
      if (amount > maxValue) {
        maxValue = amount;
        maxIndex = i;
      }
    }
    return maxIndex;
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

    final saleSummaryAsync = ref.watch(saleSummaryProvider);
    final profileInfoAsync = ref.watch(profileInfoProvider);

    final gridItems = [
      {
        "label": appText.srDashboardAttendance,
        "icon": Image.asset(
          Constants.dashBoardAttendanceIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFCFDFF9).withAlpha((.2 * 255).round()),
        "onTap": () =>
            Navigator.of(context).push(ScaleRoute(page: DailyAttendance())),
      },
      {
        "label": appText.srDashboardVisit,
        "icon": Image.asset(
          Constants.dashBoardVisitIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFDBDBDB).withAlpha((.2 * 255).round()),
        "onTap": () =>
            Navigator.of(context).push(ScaleRoute(page: VisitHome())),
      },
      {
        "label": "Nearby Shops",
        "icon": Icon(
          Icons.store_mall_directory_outlined,
          color: colorScheme.primary,
          size: 30,
        ),
        "iconBg": Color(0xFFE6F2EA),
        "onTap": () => Navigator.of(
          context,
        ).push(ScaleRoute(page: const NearbyStoresPage())),
      },
      {
        "label": appText.srDashboardOrder,
        "icon": Image.asset(
          Constants.dashBoardOrderIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFEFE8FD).withAlpha((.6 * 255).round()),
        "onTap": () => {
          ref.invalidate(distributorFilterProvider),
          Navigator.of(
            context,
          ).push(ScaleRoute(page: PrimaryOrderPartnerList())),
        },
      },
      {
        "label": appText.srDashboardSecondary,
        "icon": Image.asset(
          Constants.dashBoardSecondaryOrderIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFF9DECF).withAlpha((.2 * 255).round()),
        "onTap": () =>
            Navigator.of(context).push(ScaleRoute(page: DealerPartnerList())),
      },
      {
        "label": "Sync Center",
        "icon": Icon(Icons.sync_rounded, color: colorScheme.primary, size: 30),
        "iconBg": Color(0xFFE6F2EA),
        "onTap": () =>
            Navigator.of(context).push(ScaleRoute(page: const SyncCenter())),
      },
      {
        "label": appText.srDashboardPartner,
        "icon": Image.asset(
          Constants.dashBoardPartnerIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFE4F0F4).withAlpha((.4 * 255).round()),
        "onTap": () =>
            Navigator.of(context).push(ScaleRoute(page: AddPartner())),
      },
      {
        "label": appText.srDashboardCollection,
        "icon": Image.asset(
          Constants.dashBoardCollectionIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFF1BA109).withAlpha((.05 * 255).round()),
        "onTap": () =>
            Navigator.of(context).push(ScaleRoute(page: CollectionList())),
      },
      {
        "label": appText.srDashboardStock,
        "icon": Image.asset(
          Constants.dashBoardStockIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFFF0000).withAlpha((.08 * 255).round()),
        "onTap": () {
          final current = ref.read(srStockFilterProvider);
          ref.read(srStockFilterProvider.notifier).state = StockFilter(
            limit: current.limit,
            status: StockStatus.low.value,
          );
          Navigator.of(context).push(ScaleRoute(page: SrInventory()));
        },
        "showAlert": true,
      },
      {
        "label": appText.srDashboardDelivery,
        "icon": Image.asset(
          Constants.dashBoardDeliveryIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFFFF04A).withAlpha((.2 * 255).round()),
        "onTap": () {
          ref.read(deliveryStateProvider.notifier).reset();
          Navigator.of(context).push(ScaleRoute(page: DeliveryList()));
        },
      },
      {
        "label": appText.srDashboardDamage,
        "icon": Image.asset(
          Constants.dashBoardDamageIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFE6F2EA).withAlpha((.5 * 255).round()),
        "onTap": () => {
          Navigator.of(context).push(ScaleRoute(page: ReturnHome())),
        },
      },
      {
        "label": appText.promotions,
        "icon": Image.asset(
          Constants.dashBoardPromotionIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFEDE4DC).withAlpha((0.5 * 255).round()),
        "onTap": () => {
          Navigator.of(context).push(ScaleRoute(page: PromotionList())),
        },
      },
      {
        "label": appText.expenseIcon,
        "icon": Image.asset(
          Constants.expenseImageIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFE8EAFD).withAlpha((0.5 * 255).round()),
        "onTap": () => {
          Navigator.of(context).push(ScaleRoute(page: ExpenseHome())),
        },
      },
      {
        "label": appText.leaveIcon,
        "icon": Image.asset(
          Constants.leaveImageIcon,
          fit: BoxFit.contain,
          height: 30,
        ),
        "iconBg": Color(0xFFDDF7E8).withAlpha((0.5 * 255).round()),
        "onTap": () => {
          Navigator.of(context).push(ScaleRoute(page: LeaveHome())),
        },
      },
    ];

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(
            context,
          ).push(ScaleRoute(page: PrimaryOrderPartnerList()));
        },
        label: Icon(Icons.add, size: 30),
        shape: CircleBorder(),
        backgroundColor: colorScheme.primary,
      ),
      body: saleSummaryAsync.when(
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
                final _ = ref.refresh(saleSummaryProvider);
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
        data: (dashboardResult) {
          final summary = dashboardResult.summary;
          double weeklyProgress = 0;
          double monthlyProgress = 0;
          final target = summary?.weeklyTargetAmount;
          final achieved = summary?.weeklyAchievedAmount;

          if (target != null && target != 0 && achieved != null) {
            weeklyProgress = (achieved / target) * 100;
          }
          int weeklyProgressRounded = weeklyProgress.round();
          double weeklyProgressIndicator = weeklyProgressRounded / 100;

          final monthlyAchieved = summary?.monthlyAchievedAmount;
          final monthlyTarget = summary?.monthlyTargetAmount;
          if (monthlyAchieved != null &&
              monthlyTarget != null &&
              monthlyTarget != 0) {
            monthlyProgress = (monthlyAchieved / monthlyTarget) * 100;
          }
          int monthlyProgressRounded = monthlyProgress.round();
          double monthlyProgressIndicator = monthlyProgressRounded / 100;

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: 10,
                horizontal: widthRatio * 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    if (dashboardResult.isOffline)
                      const OfflineDashboardNotice(),
                    profileInfoAsync.when(
                      loading: () => CircularProgressIndicator(strokeWidth: 2),
                      error: (error, stack) => Column(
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
                            appText.srDashboardFailedToLoadProfile,
                            style: textTheme.bodyLarge!.copyWith(
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                      data: (data) {
                        String imageUrl = data.data?.profileImage == null
                            ? ""
                            : ref.read(serverProvider).baseUrl +
                                  data.data!.profileImage!;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${getLocalizedGreeting(appText)}, ${data.data?.name ?? ref.read(authProvider).name ?? ""}',
                                    style: textTheme.bodyLarge!.copyWith(
                                      color: colorScheme.primaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                  Text(
                                    appText.srDashboardProductiveDay,
                                    style: textTheme.bodySmall!.copyWith(
                                      color: colorScheme.tertiaryFixed
                                          .withAlpha((.6 * 255).round()),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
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
                          ],
                        );
                      },
                    ),
                    SizedBox(height: 30 * heightRatio),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha((0.05 * 255).round()),
                            blurRadius: 10,
                            spreadRadius: 1,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appText.srDashboardTodaySales,
                                  style: textTheme.bodyLarge!.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                const Spacer(),
                                Reload(
                                  onTap: () async {
                                    await Future.wait([
                                      ref.refresh(
                                        dashboardVisitListProvider.future,
                                      ),
                                      ref.refresh(saleSummaryProvider.future),
                                    ]);
                                    CustomSnackBar.showSuccess(
                                      context,
                                      appText.dataRefreshMessage,
                                    );
                                  },
                                ),
                              ],
                            ),
                            SizedBox(height: heightRatio * 10),
                            Row(
                              children: [
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: SvgPicture.asset(
                                    Constants.takaSvg,
                                    height: 16,
                                    colorFilter: ColorFilter.mode(
                                      colorScheme.primary,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  summary == null
                                      ? "-"
                                      : IntlUtils.formatIndian(
                                          summary.todaysDeliveredSalesAmount,
                                        ),
                                  style: textTheme.headlineMedium!.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: heightRatio * 15),
                            SummaryWidget(
                              orders: summary?.todaysTotalOrdersCount,
                              delivered: summary?.todaysDeliveredOrdersCount,
                              pending: summary?.todaysPendingOrdersCount,
                              cancelled: summary?.todaysCancelledOrdersCount,
                            ),
                            SizedBox(height: 15),
                            LinearProgressIndicator(
                              minHeight: 7,
                              value: weeklyProgressIndicator,
                              borderRadius: BorderRadius.circular(5),
                              color: colorScheme.secondary,
                              backgroundColor: colorScheme.tertiaryFixed
                                  .withAlpha((.5 * 255).round()),
                            ),
                            SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "${appText.srDashboardWeeklyTarget}: ",
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colorScheme.tertiaryFixed,
                                  ),
                                ),
                                Text(
                                  summary == null
                                      ? "-"
                                      : IntlUtils.formatIndian(
                                          summary.weeklyTargetAmount,
                                        ),
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colorScheme.tertiaryFixed,
                                  ),
                                ),
                                SizedBox(width: 3),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 2),
                                  child: Text(
                                    summary?.targetUnit ?? "",
                                    style: textTheme.bodySmall!.copyWith(
                                      color: colorScheme.tertiaryFixed,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Spacer(),
                                Text(
                                  summary == null
                                      ? "-"
                                      : "$weeklyProgressRounded%",
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha((0.05 * 255).round()),
                            blurRadius: 10,
                            spreadRadius: 1,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 15,
                        ),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appText.srDashboardMonthlyTarget,
                                  style: textTheme.bodyLarge!.copyWith(
                                    color: colorScheme.tertiaryFixed,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Text(
                                      "${appText.srDashboardAchieved}:",
                                      style: textTheme.bodyLarge!.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(width: 5),

                                    Text(
                                      summary == null
                                          ? "-"
                                          : IntlUtils.formatIndian(
                                              summary.monthlyAchievedAmount,
                                            ),
                                      style: textTheme.bodyLarge!.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      summary?.targetUnit ?? "",
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      "${appText.srDashboardTarget}:",
                                      style: textTheme.bodySmall!.copyWith(
                                        color: colorScheme.tertiaryFixed
                                            .withAlpha((.5 * 255).round()),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      summary == null
                                          ? "-"
                                          : IntlUtils.formatIndian(
                                              summary.monthlyTargetAmount,
                                            ),
                                      style: textTheme.bodySmall!.copyWith(
                                        color: colorScheme.tertiaryFixed
                                            .withAlpha((.5 * 255).round()),
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(width: 3),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      child: Text(
                                        summary?.targetUnit ?? "",
                                        style: textTheme.bodySmall!.copyWith(
                                          fontSize: 10,
                                          color: colorScheme.tertiaryFixed
                                              .withAlpha((.5 * 255).round()),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Spacer(),
                            Transform.scale(
                              scale: 1.6,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: monthlyProgressIndicator,
                                    strokeWidth: 4.6,
                                    color: colorScheme.primary,
                                    backgroundColor: colorScheme.tertiaryFixed
                                        .withAlpha((0.3 * 255).round()),
                                    strokeCap: StrokeCap.round,
                                  ),
                                  Text(
                                    summary == null
                                        ? "-"
                                        : "$monthlyProgressRounded%",
                                    style: TextStyle(
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 10),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: heightRatio * 20),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1,
                          ),
                      itemCount: gridItems.length,
                      itemBuilder: (context, index) {
                        final item = gridItems[index];

                        return _TappableGridItem(
                          onTap: item["onTap"] as VoidCallback,
                          child: BoxCart(
                            height: 120,
                            width: 120,
                            icon: item["icon"] as Widget,
                            iconBgColor: item["iconBg"] as Color?,
                            label: item["label"] as String,
                            labelColor: colorScheme.onSecondaryContainer,
                            bgColor: colorScheme.surface,
                            alertInfo: item["showAlert"] == true
                                ? _PulsingBadge(count: summary?.stockAlertCount)
                                : null,
                          ),
                        );
                      },
                    ),

                    _weeklySales(
                      summary?.dailySales,
                      appText,
                      textTheme,
                      colorScheme,
                    ),

                    SizedBox(height: 15),
                    Align(
                      alignment: AlignmentGeometry.centerLeft,
                      child: Text(
                        appText.srDashboardTodaysVisitPlan,
                        style: textTheme.bodyLarge!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    DashboardVisitPlan(),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _weeklySales(
    List<DailySale>? dailySales,
    AppLocalizations appText,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return dailySales == null || dailySales.isEmpty
        ? SizedBox.shrink()
        : Column(
            children: [
              SizedBox(height: 15),
              Align(
                alignment: AlignmentGeometry.centerLeft,
                child: Text(
                  appText.srDashboardWeeklySales,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(height: 5),
              AnimatedBarChart(
                data: salesToBarData(dailySales),
                selectedIndices: [highestSaleIndex(dailySales)],
                defaultBarColor: Color(0xFF4B3F72),
                selectedGlowColor: Color(0xFF4FD1C5),
                height: 350,
              ),
            ],
          );
  }
}

class _PulsingBadge extends StatefulWidget {
  final int? count;

  const _PulsingBadge({required this.count});

  @override
  State<_PulsingBadge> createState() => _PulsingBadgeState();
}

class _PulsingBadgeState extends State<_PulsingBadge> {
  int _key = 0;
  bool _shouldAnimate = true;

  @override
  void initState() {
    super.initState();
    // Stop animation after 20 seconds
    Future.delayed(const Duration(seconds: 20), () {
      if (mounted) {
        setState(() {
          _shouldAnimate = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldAnimate) {
      // Return static badge when animation stops
      return CircleAvatar(
        radius: 15,
        backgroundColor: Colors.redAccent,
        child: Text(
          "${widget.count}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey(_key),
      duration: const Duration(milliseconds: 1000),
      tween: Tween(begin: 0.9, end: 1.1),
      curve: Curves.easeInOut,
      onEnd: () {
        if (mounted && _shouldAnimate) {
          setState(() {
            _key++; // Change key to restart animation
          });
        }
      },
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: CircleAvatar(
        radius: 15,
        backgroundColor: Colors.redAccent,
        child: Text(
          "${widget.count}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class _TappableGridItem extends StatefulWidget {
  final VoidCallback onTap;
  final Widget child;

  const _TappableGridItem({required this.onTap, required this.child});

  @override
  State<_TappableGridItem> createState() => _TappableGridItemState();
}

class _TappableGridItemState extends State<_TappableGridItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: widget.child,
      ),
    );
  }
}
