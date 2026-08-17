import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/visit_end_response.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/pages/vistiplan/visit_home.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/utils/json_parse.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:flutter/material.dart';

class VisitStatusSummary extends StatelessWidget {
  final Visit visit;
  final VisitEndResponse? visitResponse;

  const VisitStatusSummary({
    super.key,
    required this.visit,
    this.visitResponse,
  });

  VisitEndResponse _finalData() {
    if (visitResponse != null) {
      return visitResponse!;
    } else {
      final startTime = JsonParse.asDateTime(visit.startTime, "startTime", {});
      final endTime = JsonParse.asDateTime(visit.endTime, "endTime", {});
      final double visitTime = (startTime != null)
          ? (endTime ?? DateTime.now())
                .difference(startTime)
                .inMinutes
                .toDouble()
          : 0.0;

      return VisitEndResponse(
        id: visit.id!,
        startTime: startTime,
        endTime: endTime,
        visitTime: visitTime,
        status: visit.status,
        notes: visit.notes,
      );
    }
  }

  Map<String, int> splitMinuteToHour(double minutesDouble) {
    final int totalMinutes = minutesDouble.round();

    return {'hours': totalMinutes ~/ 60, 'minutes': totalMinutes % 60};
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    final VisitEndResponse finalData = _finalData();
    final time = splitMinuteToHour(finalData.visitTime ?? 0.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.visitSummary,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => {Navigator.of(context).pop()},
        ),
      ),
      backgroundColor: themeData.scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsetsGeometry.symmetric(
          horizontal: 12,
          vertical: 16,
        ),
        child: Column(
          children: [
            _partnerSegment(
              finalData: finalData,
              colorScheme: colorScheme,
              textTheme: textTheme,
              appText: appText,
            ),

            _getTimeSegment(
              finalData: finalData,
              time: time,
              colorScheme: colorScheme,
              textTheme: textTheme,
              appText: appText,
            ),

            _notesSegment(
              colorScheme: colorScheme,
              textTheme: textTheme,
              notes: finalData.notes == null || finalData.notes!.isEmpty
                  ? "No notes provided!!!"
                  : finalData.notes!,
              appText: appText,
            ),

            SizedBox(height: 20),

            if (visit.visitTargetType == VisitTargetType.area)
              _totalVisitedSegment(
                visitedCount: visit.shops?.length ?? 0,
                colorScheme: colorScheme,
                textTheme: textTheme,
                appText: appText,
              ),

            Spacer(),

            AppButton(
              label: "Return to Visit Plans",
              bgColor: colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  ScaleRoute(page: const VisitHome()),
                  (route) => route.isFirst,
                );
              },
            ),

            SizedBox(height: 15),
          ],
        ),
      ),
    );
  }

  Widget _partnerSegment({
    required VisitEndResponse finalData,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AppLocalizations appText,
  }) {
    final String? shopName;
    final String? visitTypeLabel;
    final String? address;
    final Icon icon;

    if (visit.visitTargetType == VisitTargetType.partner) {
      shopName = visit.partnerInfo?.partnerShopName;
      visitTypeLabel = "Partner Visit";
      address = visit.partnerInfo?.partnerShopAddress;
      icon = Icon(Icons.handshake, size: 18, color: colorScheme.tertiaryFixed);
    } else {
      shopName = visit.postcodeName;
      visitTypeLabel = "Area Visit";
      address = "${visit.postcodeName ?? ''}, ${visit.districtName ?? ''}"
          .trim();
      icon = Icon(Icons.public, size: 18, color: colorScheme.tertiaryFixed);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha((0.25 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    icon,
                    const SizedBox(width: 5),
                    Text(
                      visitTypeLabel,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.tertiaryFixed,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: finalData.status!.color.withAlpha((.1 * 255).round()),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Icon(
                      finalData.status!.iconData,
                      color: finalData.status!.color,
                      size: 16,
                    ),
                    SizedBox(width: 5),
                    Text(
                      finalData.status!.displayValue,
                      style: textTheme.bodyMedium!.copyWith(
                        color: finalData.status!.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            shopName ?? appText.unknownShop,
            style: textTheme.headlineLarge!.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
              fontSize: 22,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Text(
                "${appText.partnerAddress}:",
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.secondaryFixedDim,
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  address ?? appText.unknownAddress,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.secondaryFixedDim,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _notesSegment({
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required String notes,
    required AppLocalizations appText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha((0.25 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.description, color: colorScheme.primary, size: 20),
              SizedBox(width: 8),
              Text(
                appText.notesRemarks,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5.0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                color: colorScheme.secondaryFixedDim.withAlpha(
                  (.1 * 255).round(),
                ),
              ),
              child: Text(
                notes,
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _getTimeSegment({
    required VisitEndResponse finalData,
    required Map<String, int> time,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AppLocalizations appText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(
            width: 1.2,
            color: colorScheme.secondaryFixedDim.withAlpha((.1 * 255).round()),
          ),
          bottom: BorderSide(
            width: 1.2,
            color: colorScheme.secondaryFixedDim.withAlpha((.2 * 255).round()),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha((0.25 * 255).round()),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // START
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.login,
                          color: colorScheme.secondary,
                          size: 18,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          appText.start,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          IntlUtils.formatHhMm(finalData.startTime) ?? "--:--",
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          IntlUtils.formatAmPm(finalData.startTime) ?? "-",
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              VerticalDivider(
                width: 24,
                thickness: 1,
                indent: 6,
                endIndent: 6,
                color: colorScheme.outline,
              ),

              // END
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.logout,
                          color: colorScheme.secondary,
                          size: 18,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          appText.end,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          IntlUtils.formatHhMm(finalData.endTime) ?? "--:--",
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          IntlUtils.formatAmPm(finalData.endTime) ?? "-",
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Divider between END and TOTAL
              VerticalDivider(
                width: 24,
                thickness: 1,
                indent: 6,
                endIndent: 6,
                color: colorScheme.outline,
              ),

              // TOTAL
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.timer,
                          color: colorScheme.secondary,
                          size: 18,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          appText.total,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (time['hours']! > 0) ...[
                          Text(
                            time['hours']!.toString(),
                            style: textTheme.bodyMedium!.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            "h",
                            style: textTheme.bodySmall!.copyWith(
                              color: colorScheme.secondaryFixedDim,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          time['minutes']!.toString().padLeft(2, '0'),
                          style: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          "m",
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _totalVisitedSegment({
    required int visitedCount,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required AppLocalizations appText,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha((0.1 * 255).round()),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Visual Indicator
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primary.withAlpha((0.08 * 255).round()),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.verified_rounded,
              color: colorScheme.primary,
              size: 32,
            ),
          ),
          const SizedBox(width: 16),
          // Labels
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appText.achievement,
                  style: textTheme.labelSmall!.copyWith(
                    color: colorScheme.secondaryFixedDim,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  appText.shopsVisited,
                  style: textTheme.titleMedium!.copyWith(
                    color: colorScheme.primaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          // The Big Number
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withAlpha((0.8 * 255).round()),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              "$visitedCount",
              style: textTheme.headlineMedium!.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
