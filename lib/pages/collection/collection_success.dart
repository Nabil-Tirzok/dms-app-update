import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:flutter/material.dart';

class CollectionSuccessful extends StatelessWidget {
  final String? receiptNo;
  final String? partnerName;
  final String? paymentMethod;
  final List<String>? referenceNos;
  final DateTime? paymentDate;
  final double? totalAmountCollected;

  const CollectionSuccessful({
    super.key,
    this.receiptNo,
    this.partnerName,
    this.paymentMethod,
    this.referenceNos,
    this.paymentDate,
    this.totalAmountCollected,
  });

  @override
  Widget build(BuildContext context) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    TextTheme textTheme = Theme.of(context).textTheme;
    ThemeData themeData = Theme.of(context);
    AppLocalizations appText = AppLocalizations.of(context)!;

    return SafeArea(
      child: Container(
        color: themeData.scaffoldBackgroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
        child: Center(
          child: Column(
            children: [
              SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withAlpha((.1 * 255).round()),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_sharp,
                  color: colorScheme.primary,
                  size: 70,
                ),
              ),
              SizedBox(height: 10),
              Text(
                appText.collectionRecorded,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                appText.successfully,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 20,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    Text(
                      appText.totalAmountCollected,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      "৳ ${IntlUtils.formatIndian(totalAmountCollected)}",
                      style: textTheme.headlineLarge!.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    Divider(
                      color: colorScheme.secondaryFixedDim.withAlpha(
                        (.2 * 255).round(),
                      ),
                    ),
                    SizedBox(height: 12),
                    _setRow(
                      label: "Receipt No",
                      values: [receiptNo ?? "N/A"],
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                    ),
                    SizedBox(height: 12),
                    _setRow(
                      label: "Partner Name",
                      values: [partnerName ?? "N/A"],
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                    ),
                    SizedBox(height: 12),
                    _setRow(
                      label: "Payment Method",
                      values: [paymentMethod ?? "N/A"],
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                    ),
                    SizedBox(height: 12),
                    _setRow(
                      label: "Reference No",
                      values: referenceNos ?? ["N/A"],
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                    ),
                    SizedBox(height: 12),
                    Divider(
                      color: colorScheme.secondaryFixedDim.withAlpha(
                        (.2 * 255).round(),
                      ),
                    ),
                    SizedBox(height: 12),
                    _setRow(
                      label: "Date & Time",
                      values: [
                        "${IntlUtils.formatHumanReadableTimeFromString(paymentDate, Constants.ddMMYYYYTimeDateFormat)}",
                      ],
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                      isOutLined: true,
                    ),
                    SizedBox(height: 12),
                  ],
                ),
              ),
              Spacer(),
              // AppButton(
              //   label: "See Receipt",
              //   onPressed: () {},
              //   bgColor: colorScheme.primary,
              //   borderRadius: BorderRadius.circular(25),
              // ),
              // SizedBox(height: 10),
              AppButton(
                label: appText.addNewCollection,
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                bgColor: Colors.transparent,
                borderRadius: BorderRadius.circular(25),
                borderColor: colorScheme.tertiaryFixed,
                textColor: colorScheme.tertiaryFixed,
                outlined: true,
              ),
              SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }

  Widget _setRow({
    required String label,
    required List<String> values,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    bool isOutLined = false,
  }) {
    return Row(
      crossAxisAlignment: values.length > 1
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 3,
          child: Text(
            label,
            style: textTheme.bodySmall!.copyWith(
              color: colorScheme.secondaryFixedDim,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          flex: 5,
          child: values.length == 1
              ? Align(
                  alignment: Alignment.centerRight,
                  child: isOutLined
                      ? IntrinsicWidth(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.secondaryFixedDim.withAlpha(
                                (.2 * 255).round(),
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              values.first,
                              style: textTheme.bodySmall!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        )
                      : Text(
                          values.first,
                          textAlign: TextAlign.right,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: values
                      .map(
                        (v) => Text(
                          v,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}
