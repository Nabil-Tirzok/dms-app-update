import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/attendance_info.dart';
import 'package:dms_app/providers/attendance_provider.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AttendanceHistory extends ConsumerStatefulWidget {
  const AttendanceHistory({super.key});

  @override
  ConsumerState<AttendanceHistory> createState() => _AttendanceHistoryState();
}

class _AttendanceHistoryState extends ConsumerState<AttendanceHistory> {
  DateTime currentDate = DateTime.now();
  int _monthChangeDirection = 0; // -1 backward, 1 forward

  @override
  void initState() {
    super.initState();
  }

  DateTime _changeMonth(DateTime date, int offset) {
    return DateTime(date.year, date.month + offset, 1);
  }

  String getMonthStart(DateTime date) {
    return "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-01";
  }

  String getMonthEnd(DateTime date) {
    final lastDay = DateTime(date.year, date.month + 1, 0).day;
    return "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${lastDay.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    final summaryAsync = ref.watch(
      attendanceSummaryProvider((
        startDate: getMonthStart(currentDate),
        endDate: getMonthEnd(currentDate),
      )),
    );

    final PaginatedListState<AttendanceInfo> attendanceState = ref.watch(
      attendanceListProvider((
        startDate: getMonthStart(currentDate),
        endDate: getMonthEnd(currentDate),
        limit: 3,
      )),
    );

    final attendanceNotifier = ref.read(
      attendanceListProvider((
        startDate: getMonthStart(currentDate),
        endDate: getMonthEnd(currentDate),
        limit: 3,
      )).notifier,
    );

    final now = DateTime.now();
    final isAtLatestMonth =
        currentDate.year == now.year && currentDate.month == now.month;

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.attendanceHistoryTitle,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        child: Column(
          children: [
            Align(
              alignment: AlignmentGeometry.centerLeft,
              child: Text(
                appText.attendanceHistoryCheckInCheckOutMessage,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.tertiaryFixed,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Month selector row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      currentDate = _changeMonth(currentDate, -1);
                      _monthChangeDirection = -1;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.only(
                      top: 10,
                      bottom: 10,
                      right: 8,
                      left: 12,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withAlpha(
                            (0.25 * 255).round(),
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_back_ios,
                      size: 15,
                      color: colorScheme.tertiaryFixed,
                    ),
                  ),
                ),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        // normalize direction to -1 or 1 (0 -> 0)
                        final dx = _monthChangeDirection == 0
                            ? 0.0
                            : (_monthChangeDirection > 0 ? 1.0 : -1.0);
                        final offsetAnimation = Tween<Offset>(
                          begin: Offset(dx, 0),
                          end: Offset.zero,
                        ).animate(animation);

                        return SlideTransition(
                          position: offsetAnimation,
                          child: FadeTransition(
                            opacity: animation,
                            child: child,
                          ),
                        );
                      },
                  child: Text(
                    "${IntlUtils.formatHumanReadableTimeFromString(currentDate.toString(), Constants.mmmmYyyyDateFormat)}",
                    key: ValueKey<String>(
                      "${IntlUtils.formatHumanReadableTimeFromString(currentDate.toString(), Constants.mmmmYyyyDateFormat)}",
                    ),
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    if (isAtLatestMonth) return;
                    setState(() {
                      currentDate = _changeMonth(currentDate, 1);
                      _monthChangeDirection = 1;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.only(
                      top: 10,
                      bottom: 10,
                      right: 12,
                      left: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withAlpha(
                            (0.25 * 255).round(),
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 15,
                      // visually indicate disabled state
                      color: isAtLatestMonth
                          ? colorScheme.tertiaryFixed.withAlpha(
                              (0.4 * 255).round(),
                            )
                          : colorScheme.tertiaryFixed,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Summary grid (non-scrollable, shrink-wrapped)
            summaryAsync.when(
              data: (data) {
                final icons = [
                  Icons.calendar_month_outlined,
                  Icons.error_outline,
                  Icons.hourglass_top_sharp,
                  Icons.work_outline,
                ];
                final labels = [
                  appText.attendanceHistoryTotalWorkingDays,
                  appText.attendanceHistoryTotalAbsentDays,
                  appText.attendanceHistoryTotalHalfDays,
                  appText.attendanceHistoryAverageHoursPerDay,
                ];
                final values = [
                  data.totalWorkedDays.toString(),
                  data.totalAbsences.toString(),
                  data.totalHalfDays.toString(),
                  IntlUtils.formatMinutesToHoursAndMinutes(
                    data.averageMinPerDay,
                  ),
                ];

                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.2,
                  children: List.generate(4, (index) {
                    return TweenAnimationBuilder<double>(
                      duration: Duration(milliseconds: 400 + index * 100),
                      tween: Tween(begin: 0.0, end: 1.0),
                      curve: Curves.easeOutBack,
                      builder: (context, value, child) {
                        return Transform.scale(scale: value, child: child);
                      },
                      child: _topContainer(
                        icon: Icon(
                          icons[index],
                          color: index == 1
                              ? colorScheme.error
                              : index == 2
                              ? Colors.yellow[700]
                              : index == 3
                              ? Colors.green[600]
                              : colorScheme.tertiaryFixed,
                          size: 25,
                        ),
                        colorScheme: colorScheme,
                        textTheme: textTheme,
                        label: labels[index],
                        value: values[index],
                      ),
                    );
                  }),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(
                child: Text(
                  appText.attendanceHistoryFailedLoadSummary,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: _buildInfiniteAttendanceItem(
                attendanceState,
                attendanceNotifier,
                appText,
                colorScheme,
                textTheme,
              ),
            ),

            const SizedBox(height: 15),

            // AppButton(
            //   label: appText.attendanceHistoryGenerateReport,
            //   onPressed: () {},
            //   bgColor: colorScheme.primary,
            //   borderRadius: BorderRadius.circular(25),
            // ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _buildInfiniteAttendanceItem(
    dynamic attendanceState,
    dynamic attendanceNotifier,
    AppLocalizations appText,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return InfiniteScrollList<AttendanceInfo>(
      state: attendanceState,
      onLoadMore: () {
        attendanceNotifier.loadMore();
      },
      onRefresh: () {
        attendanceNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0),
          child: _buildAttendanceItem(item, colorScheme, textTheme),
        );
      },
      emptyWidget: _buildEmptyWidget(appText, colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildAttendanceItem(
    AttendanceInfo attendance,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 400),
      tween: Tween(begin: 0.9, end: 1),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(15),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  attendance.recordRefDate?.isNotEmpty == true
                      ? attendance.recordRefDate!
                      : "-",
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Spacer(),
                Container(
                  decoration: BoxDecoration(
                    color: attendance.workStatus?.color.withAlpha(
                      (0.2 * 255).round(),
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10.0,
                    vertical: 5.0,
                  ),
                  child: Text(
                    '${attendance.workStatus?.displayValue}',
                    style: textTheme.bodySmall!.copyWith(
                      color: attendance.workStatus?.color,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _infoItem(
                  icon: Icons.login,
                  iconColor: Colors.teal.shade600,
                  text:
                      IntlUtils.formatHumanReadableTime(attendance.checkIn) ??
                      "--:--",
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                ),
                _infoItem(
                  icon: Icons.logout,
                  iconColor: Colors.orange.shade600,
                  text:
                      IntlUtils.formatHumanReadableTime(attendance.checkOut) ??
                      "--:--",
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                ),
                _infoItem(
                  icon: Icons.watch_later_outlined,
                  iconColor: Colors.deepPurple.shade600,
                  text: attendance.presentTime ?? "--:--",
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem({
    required IconData icon,
    required Color iconColor,
    required String text,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(width: 6),
        Text(
          text,
          style: textTheme.bodyMedium!.copyWith(
            color: colorScheme.tertiaryFixed,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyWidget(
    AppLocalizations appText,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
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
            appText.attendanceHistoryNoAttendanceFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.attendanceHistoryAddAttendanceMessage,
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

  Widget _topContainer({
    required Icon icon,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          icon,
          const SizedBox(height: 12),
          Text(
            value,
            style: textTheme.titleLarge!.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall!.copyWith(
              color: colorScheme.tertiaryFixed,
            ),
          ),
        ],
      ),
    );
  }
}
