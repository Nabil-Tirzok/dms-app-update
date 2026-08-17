import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/leave_request_model.dart';
import 'package:dms_app/pages/leave/add_leave.dart';
import 'package:dms_app/pages/leave/leave_list.dart';
import 'package:dms_app/providers/leave_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LeaveHome extends ConsumerStatefulWidget {
  const LeaveHome({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LeaveHomeState();
}

class _LeaveHomeState extends ConsumerState<LeaveHome> {
  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final appText = AppLocalizations.of(context)!;
    final leaveTypesProviderAsync = ref.watch(leaveTypesProvider);

    final PaginatedListState<LeaveRequestModel> leaveState = ref.watch(
      leaveListProvider,
    );
    final PaginatedListNotifier<LeaveRequestModel> leaveNotifier = ref.read(
      leaveListProvider.notifier,
    );

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.leaveDashboard,
          style: textTheme.titleMedium!.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: themeData.colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        // 1. Replaced static Column with NestedScrollView to prevent overflow
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, left: 16, right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appText.manageYourTimeOff,
                        style: textTheme.bodySmall!.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.secondaryFixedDim.withAlpha(
                            (.9 * 255).round(),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        appText.leaveBalances,
                        style: textTheme.bodyMedium!.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colorScheme.secondaryFixedDim.withAlpha(
                            (.9 * 255).round(),
                          ),
                        ),
                      ),

                      const SizedBox(height: 5),

                      leaveTypesProviderAsync.when(
                        data: (result) {
                          final leaveTypes = result.data;
                          if (leaveTypes == null || leaveTypes.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          const List<Color> leaveProgressColors = [
                            Color(0xFFEC5513), // Orange
                            Color(0xFF3B82F6), // Blue (#3B82F6)
                            Color(0xFF3DB981), // Mint Green (#3DB981)
                            Color(0xFF8B5CF6), // Purple
                            Color(0xFFF59E0B), // Amber
                          ];

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: leaveTypes.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final leaveType = leaveTypes[index];
                              final progressColor =
                                  leaveProgressColors[index %
                                      leaveProgressColors.length];
                              return summaryContainer(
                                title: leaveType.name,
                                progressColor: progressColor,
                                themeData: themeData,
                                appText: appText,
                                remaining: leaveType.remainingLeaves,
                                total: leaveType.maxLeaves,
                              );
                            },
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, stack) => Center(
                          child: Text(appText.failedToLoadReturnSummary),
                        ),
                      ),

                      const SizedBox(height: 12),

                      AppButton(
                        label: appText.applyForLeave,
                        onPressed: () {
                          Navigator.of(
                            context,
                          ).push(ScaleRoute(page: AddLeave()));
                        },
                        bgColor: colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                        icons: Icon(
                          Icons.add_circle,
                          color: colorScheme.surface,
                        ),
                      ),

                      const SizedBox(height: 10),

                      AppButton(
                        label: appText.myLeaveRequests,
                        textColor: colorScheme.onSecondaryContainer,
                        onPressed: () {
                          Navigator.of(
                            context,
                          ).push(ScaleRoute(page: LeaveList()));
                        },
                        bgColor: colorScheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        icons: Icon(
                          Icons.list_alt_rounded,
                          color: colorScheme.onSecondaryContainer,
                        ),
                        borderColor: colorScheme.tertiaryFixed.withAlpha(
                          (.2 * 255).round(),
                        ),
                        outlined: true,
                      ),

                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            appText.recentActivity,
                            style: textTheme.bodyMedium!.copyWith(
                              color: colorScheme.secondaryFixedDim.withAlpha(
                                (.9 * 255).round(),
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          TextButton(
                            onPressed: () {
                              Navigator.of(
                                context,
                              ).push(ScaleRoute(page: LeaveList()));
                            },
                            child: Text(
                              appText.viewAll,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ];
          },
          // 2. Removed Expanded widget here since NestedScrollView.body automatically constrains its height
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildInfiniteList(
              leaveState,
              leaveNotifier,
              colorScheme,
              textTheme,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfiniteList(
    PaginatedListState<LeaveRequestModel> expenseState,
    PaginatedListNotifier<LeaveRequestModel> expenseNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    // 1. Show loader while initial data is fetching
    if (expenseState.isLoading && expenseState.items.isEmpty) {
      return Center(child: ApiLoader(width: 200, height: 200));
    }

    // 2. Show empty widget directly when items are empty
    if (expenseState.items.isEmpty) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: _buildEmptyWidget(colorScheme, textTheme),
      );
    }

    // 3. Render your standard InfiniteScrollList when data exists
    return InfiniteScrollList<LeaveRequestModel>(
      state: expenseState,
      onLoadMore: () {
        expenseNotifier.loadMore();
      },
      onRefresh: () {
        expenseNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2),
          child: _buildLeaveItem(
            context,
            item,
            expenseNotifier,
            colorScheme,
            textTheme,
          ),
        );
      },
      emptyWidget: _buildEmptyWidget(colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildLeaveItem(
    BuildContext context,
    LeaveRequestModel item,
    PaginatedListNotifier<LeaveRequestModel> expenseNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    AppLocalizations appText = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(
          width: 1.5,
          color: colorScheme.tertiaryFixed.withAlpha((.3 * 255).round()),
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                child: item.coverImageUrl != null
                    ? ClipOval(
                        child: RoundedCachedImage(
                          imageUrl: item.coverImageUrl!,
                          width: 25,
                          height: 25,
                        ),
                      )
                    : Icon(Icons.extension, color: colorScheme.primary),
              ),

              SizedBox(width: 10),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.holidayStatusId ?? appText.unknown,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  Row(
                    children: [
                      Text(
                        IntlUtils.formatHumanReadableTimeFromString(
                              item.dateFrom,
                              Constants.mmmDdDateFormat,
                            ) ??
                            appText.unknown,
                        style: textTheme.bodySmall!.copyWith(
                          fontSize: 10,
                          color: colorScheme.secondaryFixedDim,
                        ),
                      ),
                      Text("-"),
                      Text(
                        IntlUtils.formatHumanReadableTimeFromString(
                              item.dateTo,
                              Constants.mmmDdDateFormat,
                            ) ??
                            appText.unknown,
                        style: textTheme.bodySmall!.copyWith(
                          fontSize: 10,
                          color: colorScheme.secondaryFixedDim,
                        ),
                      ),

                      SizedBox(width: 5),

                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryFixedDim,
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),

                      SizedBox(width: 5),

                      Text(
                        '${item.numberOfDays ?? 0} days',
                        style: textTheme.bodySmall!.copyWith(
                          fontSize: 10,
                          color: colorScheme.secondaryFixedDim,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            decoration: BoxDecoration(
              color: item.state?.bgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              item.state?.displayValue.toUpperCase() ??
                  LeaveState.unknown.displayValue,
              style: textTheme.bodySmall!.copyWith(
                color: item.state?.color,
                fontWeight: FontWeight.w600,
              ),
            ),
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
            Icons.receipt_long,
            size: 64,
            color: colorScheme.onSecondaryContainer.withAlpha(
              (.3 * 255).round(),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            appText.noLeaveRecordFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.leaveWillAppearOnceAdded,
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

  Widget summaryContainer({
    String? title,
    double? remaining,
    double? total,
    required Color progressColor,
    required ThemeData themeData,
    required AppLocalizations appText,
  }) {
    final progress = total == null || total == 0
        ? 0.0
        : (remaining ?? 0) / total;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: themeData.colorScheme.surface,
        border: Border.all(
          color: themeData.colorScheme.tertiaryFixed.withAlpha(
            (.3 * 255).round(),
          ),
          width: 1.3,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          children: [
            Positioned(
              top: -110,
              right: -110,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  color: progressColor.withAlpha((0.09 * 255).round()),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (title ?? appText.unknown).toUpperCase(),
                    style: themeData.textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w700,
                      color: themeData.colorScheme.secondaryFixedDim,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        remaining?.toStringAsFixed(2) ?? "NA",
                        style: themeData.textTheme.headlineLarge!.copyWith(
                          color: progressColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 24,
                        ),
                      ),
                      Text(
                        ' / ${total?.toStringAsFixed(2) ?? "NA"}',
                        style: themeData.textTheme.bodyMedium!.copyWith(
                          color: themeData.colorScheme.secondaryFixedDim
                              .withAlpha((.9 * 255).round()),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    appText.remainingDays,
                    style: themeData.textTheme.bodySmall!.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: themeData.colorScheme.secondaryFixedDim.withAlpha(
                        (.9 * 255).round(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    color: progressColor,
                    backgroundColor: themeData.colorScheme.tertiaryFixed
                        .withAlpha((.2 * 255).round()),
                    value: progress.clamp(0.0, 1.0),
                    borderRadius: BorderRadius.circular(10),
                    minHeight: 6,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
