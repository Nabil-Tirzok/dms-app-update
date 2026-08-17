import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/leave_filter.dart';
import 'package:dms_app/models/leave_request_model.dart';
import 'package:dms_app/pages/leave/add_leave.dart';
import 'package:dms_app/pages/leave/leave_details.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/leave_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:dms_app/widgets/top_menu_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LeaveList extends ConsumerStatefulWidget {
  const LeaveList({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LeaveListState();
}

class _LeaveListState extends ConsumerState<LeaveList> {
  final TextEditingController _statusController = TextEditingController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      ref.read(leaveFilterProvider.notifier).state = const LeaveFilter();
    });
    super.initState();
  }

  @override
  void dispose() {
    _statusController.dispose();
    super.dispose();
  }

  final List<TabItem> _statusList = LeaveState.values
      .where((status) => status != LeaveState.unknown)
      .map((status) => TabItem(label: status.displayValue, mark: status.value!))
      .toList();

  void _onStatusChanged(String? value) {
    _statusController.text = value ?? '';

    _applyFilters(status: value);
  }

  void _applyFilters({String? status}) {
    final current = ref.read(leaveFilterProvider);
    final next = current.copyWith(status: status);

    if (next == current) return;

    ref.read(leaveFilterProvider.notifier).state = next;
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final appText = AppLocalizations.of(context)!;
    final token = ref.read(authProvider).token;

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
          appText.myLeaveRequests,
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
      floatingActionButton: GestureDetector(
        onTap: () => Navigator.push(context, ScaleRoute(page: AddLeave())),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.primary,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Icon(Icons.add, color: Colors.white, size: 30),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 18),
          child: Column(
            children: [
              Tabs(
                tabs: _statusList,
                initialIndex: 0,
                onTabSelected: (cat) {
                  _onStatusChanged(cat.mark);
                },
                labelColor: colorScheme.primary,
                underlineTabColor: colorScheme.primary,
                unselectedColor: colorScheme.secondaryFixedDim,
              ),
              const SizedBox(height: 10),

              Expanded(
                child: _buildInfiniteList(
                  leaveState,
                  leaveNotifier,
                  colorScheme,
                  textTheme,
                  token,
                ),
              ),
            ],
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
    String token,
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
        return InkWell(
          onTap: () {
            Navigator.of(context).push(
              ScaleRoute(
                page: LeaveDetails(leaveItem: item, token: token),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2),
            child: _buildLeaveItem(
              context,
              item,
              expenseNotifier,
              colorScheme,
              textTheme,
            ),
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
    final String? startDateStr = IntlUtils.formatHumanReadableTimeFromString(
      item.dateFrom,
      item.dateTo == null
          ? Constants.mmMDdYyyySpaceDateFormat
          : Constants.mmmDdDateFormat,
    );

    final String dateDisplay = startDateStr == null
        ? (appText.unknown)
        : item.dateTo == null
        ? startDateStr
        : "$startDateStr - ${IntlUtils.formatHumanReadableTimeFromString(item.dateTo, Constants.mmMDdYyyySpaceDateFormat) ?? ''}";
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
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

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Left Avatar
              CircleAvatar(
                radius: 24,
                child: item.coverImageUrl != null
                    ? ClipOval(
                        child: RoundedCachedImage(
                          imageUrl: item.coverImageUrl!,
                          width:
                              48, // Adjusted width/height to match radius (24 * 2)
                          height: 48,
                        ),
                      )
                    : Icon(Icons.extension, color: colorScheme.primary),
              ),

              const SizedBox(width: 10),

              // 2. Middle Content (Expanded takes all remaining horizontal space)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.holidayStatusId ?? appText.unknown,
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.name ?? appText.unknown,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // 3. Right Status Tag (Pushed to the far right automatically by Expanded)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                decoration: BoxDecoration(
                  color: item.state?.bgColor,
                  border: Border.all(
                    width: 1.2,
                    color: item.state!.color.withAlpha((.3 * 255).round()),
                  ),
                  borderRadius: BorderRadius.circular(15),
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

          Divider(
            color: colorScheme.tertiaryFixed.withAlpha((.1 * 255).round()),
            thickness: 1.4,
          ),

          SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                appText.duration,
                style: textTheme.bodySmall!.copyWith(
                  fontSize: 10,
                  color: colorScheme.tertiaryFixed.withAlpha(
                    (.7 * 255).round(),
                  ),
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                appText.dates,
                style: textTheme.bodySmall!.copyWith(
                  fontSize: 10,
                  color: colorScheme.tertiaryFixed.withAlpha(
                    (.7 * 255).round(),
                  ),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "${item.numberOfDays ?? 0} ${appText.days}",
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                dateDisplay,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          SizedBox(height: 3),

          Divider(
            color: colorScheme.tertiaryFixed.withAlpha((.1 * 255).round()),
            thickness: 1.1,
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${appText.appliedOn} ${IntlUtils.formatHumanReadableTimeFromString(item.appliedOnDate, Constants.mmmDdDateFormat) ?? appText.unknown}',
                style: textTheme.bodySmall!.copyWith(
                  fontSize: 10,
                  color: colorScheme.tertiaryFixed.withAlpha(
                    (.7 * 255).round(),
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: colorScheme.tertiaryFixed.withAlpha((.7 * 255).round()),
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
