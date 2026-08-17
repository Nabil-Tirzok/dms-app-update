import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/expense_info.dart';
import 'package:dms_app/pages/expense/expense_home.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/image_slider.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:dms_app/widgets/timeline_step_model.dart';
import 'package:flutter/material.dart';

class ExpenseDetails extends StatelessWidget {
  final ExpenseItem expenseItem;

  const ExpenseDetails({super.key, required this.expenseItem});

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
          appText.expenseDetails,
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                getTopContainer(
                  imageLink: expenseItem.expenseTypeImageUrl,
                  expenseType: expenseItem.expenseType,
                  expenseName: expenseItem.name,
                  amount: expenseItem.amount,
                  currency: expenseItem.currency,
                  expenseState: expenseItem.state,
                  themeData: themeData,
                  appText: appText,
                ),

                if (expenseItem.refusedReason != null &&
                    expenseItem.refusedReason!.isNotEmpty) ...[
                  SizedBox(height: 20),
                  rejectionReasonContainer(expenseItem.refusedReason!, appText),
                ],

                SizedBox(height: 20),

                informationContainer(
                  expenseDate: expenseItem.date,
                  description: expenseItem.description,
                  themeData: themeData,
                  appText: appText,
                ),

                if (expenseItem.date != null) ...[
                  SizedBox(height: 20),
                  statusContainer(
                    submitDate: expenseItem.date!,
                    reviewDate: expenseItem.approvedOn,
                    reviewBy: expenseItem.approvedBy,
                    expenseState: expenseItem.state!,
                    themeData: themeData,
                    appText: appText,
                  ),
                ],

                SizedBox(height: 20),

                imageContainer(
                  themeData: themeData,
                  attachments: expenseItem.attachments,
                  appText: appText,
                ),

                SizedBox(height: 20),

                AppButton(
                  label: appText.returnToExpenseHub,
                  bgColor: colorScheme.primary,
                  onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    ScaleRoute(page: ExpenseHome()),
                    ((route) => route.isFirst),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget imageContainer({
    List<String?>? attachments,
    required ThemeData themeData,
    required AppLocalizations appText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: themeData.colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: themeData.colorScheme.shadow.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appText.receiptPreview,
            style: themeData.textTheme.bodyMedium!.copyWith(
              color: themeData.colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                width: 2,
                color: themeData.colorScheme.secondaryFixedDim.withAlpha(
                  (.2 * 255).round(),
                ),
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: ImageSlider(
              imageUrls: attachments!.whereType<String>().toList(),
              height: 250,
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ],
      ),
    );
  }

  Widget statusContainer({
    required DateTime submitDate,
    DateTime? reviewDate,
    String? reviewBy,
    required ExpenseState expenseState,
    required ThemeData themeData,
    required AppLocalizations appText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: themeData.colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: themeData.colorScheme.shadow.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TimelineTree(
        steps: [
          TimelineStepModel(
            title: Text(
              appText.submitted,
              style: themeData.textTheme.bodyMedium!.copyWith(
                color: themeData.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
            timestamp: Text(
              IntlUtils.formatHumanReadableTimeFromString(
                submitDate,
                Constants.mmMDdYYYYTimeDateFormat,
              )!,
              style: themeData.textTheme.bodySmall!.copyWith(
                color: themeData.colorScheme.onSecondaryContainer,
              ),
            ),
            status: TimelineStatus.completed,
          ),
          if (reviewDate != null)
            TimelineStepModel(
              title: Text(
                expenseState == ExpenseState.refused
                    ? appText.rejected
                    : appText.approved,
                style: themeData.textTheme.bodyMedium!.copyWith(
                  color: themeData.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              timestamp: Text(
                IntlUtils.formatHumanReadableTimeFromString(
                  reviewDate,
                  Constants.mmMDdYYYYTimeDateFormat,
                )!,
                style: themeData.textTheme.bodySmall!.copyWith(
                  color: themeData.colorScheme.onSecondaryContainer,
                ),
              ),
              actor: reviewBy,
              status: TimelineStatus.rejected,
            ),
        ],
      ),
    );
  }

  Widget informationContainer({
    DateTime? expenseDate,
    String? description,
    required ThemeData themeData,
    required AppLocalizations appText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: themeData.colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: themeData.colorScheme.shadow.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            appText.information,
            style: themeData.textTheme.bodyMedium!.copyWith(
              color: themeData.colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),

          Divider(
            color: themeData.colorScheme.onSecondaryContainer.withAlpha(
              (.1 * 255).round(),
            ),
            thickness: .5,
          ),

          SizedBox(height: 8),

          Text(
            appText.dateOfExpense,
            style: themeData.textTheme.bodySmall!.copyWith(
              color: themeData.colorScheme.onSecondaryContainer.withAlpha(
                (.7 * 255).round(),
              ),
            ),
          ),

          Text(
            IntlUtils.formatHumanReadableTimeFromString(
                  expenseDate,
                  Constants.mmmmDdYyyyDateFormat,
                ) ??
                appText.unknown,
            style: themeData.textTheme.bodyMedium!.copyWith(
              color: themeData.colorScheme.onSecondaryContainer,
            ),
          ),

          SizedBox(height: 15),

          Text(
            appText.notes,
            style: themeData.textTheme.bodySmall!.copyWith(
              color: themeData.colorScheme.onSecondaryContainer.withAlpha(
                (.7 * 255).round(),
              ),
            ),
          ),

          Text(
            description ?? appText.noteNotProvided,
            style: themeData.textTheme.bodyMedium!.copyWith(
              color: themeData.colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  Widget rejectionReasonContainer(
    String rejectionReason,
    AppLocalizations appText,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
      decoration: BoxDecoration(
        color: ExpenseState.refused.color.withAlpha((.14 * 255).round()),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          width: .5,
          color: ExpenseState.refused.color.withAlpha((.6 * 255).round()),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error, color: ExpenseState.refused.color),

          SizedBox(width: 10),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appText.rejectionReason,
                style: TextStyle(
                  color: ExpenseState.refused.color,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),

              SizedBox(height: 4),

              Text(
                rejectionReason,
                style: TextStyle(
                  color: ExpenseState.refused.color,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget getTopContainer({
    String? imageLink,
    String? expenseType,
    String? expenseName,
    double? amount,
    String? currency,
    ExpenseState? expenseState,
    required ThemeData themeData,
    required AppLocalizations appText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: themeData.colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: themeData.colorScheme.shadow.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: themeData.colorScheme.primary.withAlpha(
                  (.6 * 255).round(),
                ),
                child: expenseItem.expenseTypeImageUrl != null
                    ? ClipOval(
                        child: RoundedCachedImage(
                          imageUrl: expenseItem.expenseTypeImageUrl!,
                          width: 45,
                          height: 45,
                        ),
                      )
                    : Icon(
                        Icons.extension,
                        color: themeData.colorScheme.primary,
                      ),
              ),

              SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expenseType ?? appText.unknown,
                      style: themeData.textTheme.bodyLarge!.copyWith(
                        color: themeData.colorScheme.onSecondaryContainer
                            .withAlpha((.7 * 255).round()),
                      ),
                    ),
                    Text(
                      expenseName ?? appText.unknown,
                      style: themeData.textTheme.headlineSmall!.copyWith(
                        color: themeData.colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                        fontSize: 22,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                currency ?? appText.unknown,
                style: themeData.textTheme.headlineMedium!.copyWith(
                  color: themeData.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w500,
                  fontSize: 24,
                  letterSpacing: -1.5,
                ),
              ),

              SizedBox(width: 8),

              Text(
                IntlUtils.formatIndian(amount),
                style: themeData.textTheme.headlineMedium!.copyWith(
                  color: themeData.colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w500,
                  fontSize: 24,
                ),
              ),
            ],
          ),

          SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: expenseState?.color.withAlpha((.3 * 255).round()),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cancel, size: 14, color: expenseState?.color),
                SizedBox(width: 5),
                Text(
                  expenseState?.displayValue ?? appText.unknown,
                  style: themeData.textTheme.bodySmall!.copyWith(
                    color: expenseState?.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
