import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/leave_request_model.dart';
import 'package:dms_app/repositories/leave_repo.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:dms_app/widgets/timeline_step_model.dart';
import 'package:flutter/material.dart';

class LeaveDetails extends StatelessWidget {
  final LeaveRequestModel leaveItem;
  final String token;

  const LeaveDetails({super.key, required this.leaveItem, required this.token});

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    final appText = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.leaveDetails,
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
        child: Padding(
          padding: const EdgeInsetsGeometry.symmetric(
            vertical: 12,
            horizontal: 14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsetsGeometry.symmetric(
                      vertical: 18,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      border: Border.all(
                        color: themeData.colorScheme.tertiaryFixed.withAlpha(
                          (.3 * 255).round(),
                        ),
                        width: 1.1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              leaveItem.holidayStatusId ?? appText.unknown,
                              style: textTheme.headlineSmall!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w700,
                                fontSize: 20,
                              ),
                            ),
                            CircleAvatar(
                              radius: 24,
                              child: leaveItem.coverImageUrl != null
                                  ? ClipOval(
                                      child: RoundedCachedImage(
                                        imageUrl: leaveItem.coverImageUrl!,
                                        width:
                                            48, // Adjusted width/height to match radius (24 * 2)
                                        height: 48,
                                      ),
                                    )
                                  : Icon(
                                      Icons.extension,
                                      color: colorScheme.primary,
                                    ),
                            ),
                          ],
                        ),

                        Divider(
                          color: colorScheme.tertiaryFixed.withAlpha(
                            (.1 * 255).round(),
                          ),
                          thickness: 1.4,
                        ),

                        SizedBox(height: 5),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appText.duration,
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colorScheme.tertiaryFixed.withAlpha(
                                      (.7 * 255).round(),
                                    ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 5),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.watch_later_rounded,
                                      color: colorScheme.primary,
                                      size: 18,
                                    ),

                                    SizedBox(width: 5),

                                    Text(
                                      '${leaveItem.numberOfDays ?? 0} ${appText.days}',
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: colorScheme.onSecondaryContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  appText.dates,
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colorScheme.tertiaryFixed.withAlpha(
                                      (.7 * 255).round(),
                                    ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                SizedBox(height: 5),

                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_month,
                                      color: colorScheme.primary,
                                      size: 18,
                                    ),

                                    SizedBox(width: 5),

                                    Text(
                                      IntlUtils.formatHumanReadableTimeFromString(
                                            leaveItem.dateFrom,
                                            Constants.mmmDdDateFormat,
                                          ) ??
                                          appText.unknown,
                                      style: textTheme.bodySmall!.copyWith(
                                        color: colorScheme.onSecondaryContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      " - ",
                                      style: textTheme.bodySmall!.copyWith(
                                        color: colorScheme.onSecondaryContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      IntlUtils.formatHumanReadableTimeFromString(
                                            leaveItem.dateTo,
                                            Constants.mmmDdDateFormat,
                                          ) ??
                                          appText.unknown,
                                      style: textTheme.bodySmall!.copyWith(
                                        color: colorScheme.onSecondaryContainer,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),

                        SizedBox(height: 8),

                        Divider(
                          color: colorScheme.tertiaryFixed.withAlpha(
                            (.1 * 255).round(),
                          ),
                          thickness: 1.4,
                        ),

                        SizedBox(height: 5),

                        Text(
                          appText.reason,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.tertiaryFixed.withAlpha(
                              (.7 * 255).round(),
                            ),
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          leaveItem.description ??
                              appText.noDescriptionProvidedForLeave,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 10),

                  Text(
                    appText.requestJourney,
                    style: textTheme.headlineSmall!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),

                  SizedBox(height: 10),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsetsGeometry.symmetric(
                      vertical: 18,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      border: Border.all(
                        color: themeData.colorScheme.tertiaryFixed.withAlpha(
                          (.3 * 255).round(),
                        ),
                        width: 1.1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TimelineTree(
                      steps: [
                        TimelineStepModel(
                          title: Text(
                            appText.requestSubmitted,
                            style: textTheme.bodySmall!.copyWith(
                              color: colorScheme.onSecondaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          timestamp: Text(
                            IntlUtils.formatHumanReadableTimeFromString(
                              leaveItem.appliedOnDate,
                              Constants.mmMDdYYYYTimeDateFormat,
                            )!,
                            style: themeData.textTheme.bodySmall!.copyWith(
                              color: themeData.colorScheme.onSecondaryContainer,
                            ),
                          ),
                          status: TimelineStatus.completed,
                          connectingLineColor: colorScheme.primary,
                          statusStyle: StatusStyle(
                            accentColor: colorScheme.surface,
                            backgroundColor: colorScheme.primary,
                            icon: Icons.check_rounded,
                          ),
                          actor: "Confirmed by System",
                        ),
                        if (leaveItem.approvedOn != null)
                          TimelineStepModel(
                            title: Text(
                              appText.managerReview,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            timestamp: Text(
                              IntlUtils.formatHumanReadableTimeFromString(
                                leaveItem.approvedOn,
                                Constants.mmMDdYYYYTimeDateFormat,
                              )!,
                              style: themeData.textTheme.bodySmall!.copyWith(
                                color:
                                    themeData.colorScheme.onSecondaryContainer,
                              ),
                            ),
                            status: TimelineStatus.completed,
                            statusStyle: StatusStyle(
                              accentColor: colorScheme.surface,
                              backgroundColor: colorScheme.primary,
                              icon: Icons.remove_red_eye,
                            ),
                            actor:
                                "Reviewd by ${leaveItem.approvedBy ?? "Unknown"}",
                          ),
                      ],
                    ),
                  ),
                ],
              ),

              Column(
                children: [
                  AppButton(
                    label: leaveItem.state == LeaveState.confirm
                        ? appText.cancelRequest
                        : appText.backToLeaveList,
                    outlined: true,
                    borderColor: colorScheme.primary,
                    icons: leaveItem.state == LeaveState.confirm
                        ? Icon(
                            Icons.cancel,
                            color: colorScheme.primary,
                            size: 20,
                          )
                        : null,
                    onPressed: () async {
                      if (leaveItem.state != LeaveState.confirm) {
                        Navigator.pop(context);
                        return;
                      }
                      final LeaveRepo leaveRepo = LeaveRepo();
                      final response = await leaveRepo.deleteLeave(
                        leaveItem.id!,
                        token,
                      );
                      if (response.isSuccess) {
                        CustomSnackBar.showSuccess(
                          context,
                          "Leave has be cancelled successfully",
                        );
                      } else {
                        CustomSnackBar.showError(
                          context,
                          response.errorMessage ??
                              "Something went wrong. Failed to cancel leave",
                        );
                      }
                    },
                  ),

                  SizedBox(height: 8),

                  Text(
                    appText.requestCanBeCancelled,
                    style: textTheme.bodySmall!.copyWith(
                      fontSize: 10,
                      color: colorScheme.tertiaryFixed.withAlpha(
                        (.7 * 255).round(),
                      ),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 30),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
