import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/dealer_dashboard_data.dart';
import 'package:dms_app/models/reward_info.dart';
import 'package:dms_app/models/reward_transfer_response.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/dealer_dashboard_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/reward_provider.dart';
import 'package:dms_app/repositories/reward_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/error_popup.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RewardHome extends ConsumerStatefulWidget {
  const RewardHome({super.key});

  @override
  ConsumerState<RewardHome> createState() => _RewardHomeState();
}

class _RewardHomeState extends ConsumerState<RewardHome> {
  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final PaginatedListState<RewardInfo> rewardInfoState = ref.watch(
      rewardListProvider,
    );
    final PaginatedListNotifier<RewardInfo> rewardNotifier = ref.read(
      rewardListProvider.notifier,
    );
    final dashboardAsync = ref.watch(dealerDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.myWallet,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: themeData.scaffoldBackgroundColor,
      ),
      backgroundColor: themeData.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopSummary(dashboardAsync, colorScheme, textTheme),
              SizedBox(height: 15),
              AppButton(
                label: appText.transferPointsToLavishoPower,
                icon: Icons.currency_exchange,
                onPressed: () {
                  final balance =
                      dashboardAsync.value?.summary?.totalPoints?.toDouble() ??
                      0.0;
                  _showTransferSheet(
                    context,
                    colorScheme,
                    textTheme,
                    balance,
                    rewardNotifier,
                  );
                  rewardNotifier.refresh();
                },
                borderRadius: BorderRadius.circular(25),
                bgColor: colorScheme.primary,
              ),
              SizedBox(height: 15),
              Text(
                appText.recentActivity,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 5),

              Expanded(
                child: _buildInfiniteList(
                  rewardInfoState,
                  rewardNotifier,
                  colorScheme,
                  textTheme,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfiniteList(
    PaginatedListState<RewardInfo> rewardState,
    PaginatedListNotifier<RewardInfo> rewardNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return InfiniteScrollList<RewardInfo>(
      state: rewardState,
      onLoadMore: () {
        rewardNotifier.loadMore();
      },
      onRefresh: () {
        rewardNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2),
          child: _buildRewardItem(context, item, colorScheme, textTheme),
        );
      },
      emptyWidget: _buildEmptyWidget(colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildRewardItem(
    BuildContext context,
    RewardInfo rewardInfo,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    String sign = "";
    if (rewardInfo.state == RewardRequestState.paid ||
        rewardInfo.state == RewardRequestState.approved) {
      sign = "+";
    } else if (rewardInfo.state == RewardRequestState.pending) {
      sign = "-";
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha((0.25 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: rewardInfo.state?.color.withAlpha((.1 * 255).round()),
            ),
            child: Icon(
              rewardInfo.state?.iconData,
              color: rewardInfo.state?.color,
            ),
          ),

          SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rewardInfo.state?.message ?? "",
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: 5),

                Text(
                  IntlUtils.formatHumanReadableTimeFromString(
                        rewardInfo.requestDate,
                        Constants.mmMDdYySpaceDateFormat,
                      ) ??
                      "",
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.secondaryFixedDim,
                  ),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "$sign${rewardInfo.points?.toStringAsFixed(0) ?? "0"} Pts",
                style: textTheme.bodyMedium!.copyWith(
                  color:
                      rewardInfo.state == RewardRequestState.approved ||
                          rewardInfo.state == RewardRequestState.paid
                      ? RewardRequestState.approved.color
                      : colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),

              SizedBox(height: 5),

              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 2,
                  horizontal: 10,
                ),
                decoration: BoxDecoration(
                  color: rewardInfo.state?.color.withAlpha((.1 * 255).round()),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text(
                  rewardInfo.state?.displayValue ?? "",
                  style: textTheme.bodySmall!.copyWith(
                    color: rewardInfo.state?.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget(ColorScheme colorScheme, TextTheme textTheme) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.store_outlined,
            size: 64,
            color: colorScheme.onSecondaryContainer.withAlpha(
              (.3 * 255).round(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            appText.noTransferPlanFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.rewardTransferWillAppearOnceAdded,
            style: textTheme.bodySmall!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.4 * 255).round(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSummary(
    AsyncValue<DealerDashboardData> dashboardAsync,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.surface,
            colorScheme.secondaryContainer,
            colorScheme.surface,
          ],
          stops: const [0.0, 0.20, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.08 * 255).round()),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            appText.availableBalance,
            style: textTheme.bodyMedium!.copyWith(
              color: colorScheme.secondaryFixedDim,
            ),
          ),
          const SizedBox(height: 10),

          dashboardAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(),
            ),
            error: (err, st) => SizedBox(
              width: 350,
              child: ErrorPopup(
                message: Text(appText.failedToLoadData),
                buttonText: Text(appText.srDashboardRetry),
                buttonTextColor: colorScheme.onPrimary,
                buttonColor: colorScheme.onTertiary,
                backgroundColor: colorScheme.errorContainer,
                onPressed: () {
                  ref.invalidate(dealerDashboardProvider);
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
            data: (data) {
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        "${data.summary?.totalPoints == null ? 0 : IntlUtils.formatIndian(data.summary?.totalPoints)}",
                        style: textTheme.headlineLarge!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        "Pts",
                        style: textTheme.headlineSmall!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryFixedDim.withAlpha(
                        (.09 * 255).round(),
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.payments_rounded,
                              color: Colors.green.shade700,
                              size: 18,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              "৳ ${data.summary?.totalPoints == null ? 0 : IntlUtils.formatIndian(data.summary?.totalPoints)}",
                              style: textTheme.bodyLarge!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5),
                        Text(
                          appText.conversionRate,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showTransferSheet(
    BuildContext context,
    ColorScheme colorScheme,
    TextTheme textTheme,
    double currentBalance,
    PaginatedListNotifier<RewardInfo> rewardNotifier,
  ) {
    final TextEditingController amountController = TextEditingController();
    double remainingPoints = currentBalance;
    bool isSubmitting = false;

    AppLocalizations appText = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    appText.transferPoints,
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    "${appText.remaining}: ${IntlUtils.formatIndian(remainingPoints)} Pts",
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: remainingPoints < 0
                          ? colorScheme.error
                          : colorScheme.secondaryFixedDim,
                    ),
                  ),
                  const SizedBox(height: 24),

                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    style: textTheme.titleLarge?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                    onChanged: (value) {
                      final enteredAmount = double.tryParse(value) ?? 0;
                      setModalState(() {
                        remainingPoints = currentBalance - enteredAmount;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Enter amount",
                      prefixIcon: Icon(
                        Icons.stars_rounded,
                        color: colorScheme.primary,
                      ),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest.withAlpha(
                        (0.3 * 255).round(),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      suffixText: "Pts",
                      suffixStyle: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  AppButton(
                    label: isSubmitting ? "Processing..." : "Confirm Transfer",
                    loading: isSubmitting,
                    onPressed:
                        (remainingPoints < 0 || amountController.text.isEmpty)
                        ? null
                        : () async {
                            try {
                              ApiResult<RewardTransferResponse> apiResult =
                                  await RewardRepo().transferPoints(
                                    points:
                                        int.tryParse(
                                          amountController.text.trim(),
                                        ) ??
                                        0,
                                    token: ref.read(authProvider).token,
                                  );
                              Navigator.of(context).pop();
                              if (apiResult.isSuccess) {
                                CustomSnackBar.showSuccess(
                                  context,
                                  "Points transferred successfully",
                                );
                              } else {
                                CustomSnackBar.showError(
                                  context,
                                  apiResult.errorMessage ??
                                      "Failed to transfer points",
                                );
                              }
                            } finally {
                              setModalState(() => isSubmitting = false);
                              ref.invalidate(dealerDashboardProvider);
                              rewardNotifier.refresh();
                            }
                          },
                    borderRadius: BorderRadius.circular(25),
                    bgColor:
                        (remainingPoints < 0 || amountController.text.isEmpty)
                        ? colorScheme.outlineVariant
                        : colorScheme.primary,
                  ),
                  SafeArea(top: false, child: SizedBox(height: 10)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
