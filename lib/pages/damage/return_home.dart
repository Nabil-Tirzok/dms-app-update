import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/models/return_summary_info.dart';
import 'package:dms_app/pages/damage/delivery_list.dart';
import 'package:dms_app/pages/damage/return_list.dart';
import 'package:dms_app/providers/return_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

class ReturnHome extends ConsumerStatefulWidget {
  const ReturnHome({super.key});

  @override
  ConsumerState<ReturnHome> createState() => _ReturnHomeState();
}

class _ReturnHomeState extends ConsumerState<ReturnHome> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final returnSummaryAsync = ref.watch(returnSummaryProvider);
    final homeReturnListAsync = ref.watch(homeReturnListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.returns,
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
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appText.manageFieldReplacementsAndStockReturns,
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.tertiaryFixed,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 20),
              returnSummaryAsync.when(
                loading: () => Center(
                  child: CircularProgressIndicator(color: colorScheme.primary),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 150,
                        width: 150,
                        child: Lottie.asset(
                          Constants.errorLoadingDataAnimation,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        appText.failedToLoadReturnSummary,
                        style: textTheme.bodyLarge!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                data: (data) =>
                    _buildSummary(data.data, colorScheme, textTheme),
              ),
              SizedBox(height: 15),

              AppButton(
                label: appText.initiateNewReturn,
                onPressed: () {
                  Navigator.of(context).push(ScaleRoute(page: DeliveryList()));
                },
                bgColor: Color(0xFF5417CF),
                textColor: Colors.white,
                icons: Icon(Icons.add_circle, color: Colors.white),
                borderRadius: BorderRadius.circular(25),
              ),

              SizedBox(height: 15),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    appText.recentActivity,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.of(
                        context,
                      ).push(ScaleRoute(page: ReturnList()));
                    },
                    child: Text(
                      appText.viewAll,
                      style: textTheme.bodySmall!.copyWith(
                        color: Color(0xFF5417CF),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10),

              homeReturnListAsync.when(
                loading: () => Center(
                  child: CircularProgressIndicator(color: colorScheme.primary),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 150,
                        width: 150,
                        child: Lottie.asset(
                          Constants.errorLoadingDataAnimation,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        appText.failedToLoadReturnActivities,
                        style: textTheme.bodyLarge!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                data: (data) =>
                    _buildListView(data.items, colorScheme, textTheme),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListView(
    List<Picking> pickings,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return ListView.builder(
      shrinkWrap: true,
      itemCount: pickings.length,
      itemBuilder: (context, index) {
        final picking = pickings[index];
        return Card(
          color: colorScheme.surface,
          shadowColor: Colors.black.withAlpha((0.06 * 255).round()),
          child: ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 5,
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    picking.partner?.shopName ?? appText.unknownShop,
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      overflow: TextOverflow.ellipsis,
                    ),
                    maxLines: 1,
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: picking.status?.returnTextColor.withAlpha(
                      (0.2 * 255).round(),
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    picking.status?.returnValue ?? "",
                    style: textTheme.bodySmall!.copyWith(
                      color: picking.status?.returnTextColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    picking.partner?.userRole != null
                        ? Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorScheme.tertiaryFixed,
                            ),
                          )
                        : SizedBox.shrink(),
                    Text(
                      picking.partner?.userRole != null ? " Type: " : "",
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.tertiaryFixed,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      picking.partner?.userRole != null
                          ? "${picking.partner?.userRole?.displayName} "
                          : "",
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.tertiaryFixed,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.tertiaryFixed,
                      ),
                    ),
                    Text(
                      picking.reference != null
                          ? " ID: ${picking.reference}"
                          : "",
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.tertiaryFixed,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                Text(
                  IntlUtils.formatRelativeDateTime(
                    picking.statusUpdatedAt,
                    context,
                  ),
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.secondaryFixedDim,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummary(
    ReturnSummaryInfo? returnSummary,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                icon: Icon(Icons.inventory, color: Color(0xFF2563EB)),
                iconBgColor: Color(0xFF2563EB).withAlpha((.08 * 255).round()),
                bgColor: colorScheme.surface,
                label: Text(
                  appText.newRequests,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.tertiaryFixed,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
                amountValue: returnSummary?.totalDeliveries ?? 0,
                amountValueColor: colorScheme.onSecondaryContainer,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _buildSummaryCard(
                icon: Icon(
                  Icons.hourglass_top_rounded,
                  color: Color(0xFFD97706),
                ),
                iconBgColor: Color(0xFFD97706).withAlpha((.08 * 255).round()),
                bgColor: colorScheme.surface,
                label: Text(
                  appText.pendingAdmin,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.tertiaryFixed,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
                amountValue: returnSummary?.pendingDeliveries ?? 0,
                amountValueColor: colorScheme.onSecondaryContainer,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                icon: Icon(
                  Icons.inventory_2_outlined,
                  color: Colors.teal.shade500,
                ),
                iconBgColor: Colors.teal.shade500.withAlpha(
                  (.08 * 255).round(),
                ),
                bgColor: colorScheme.surface,
                label: Text(
                  appText.waitingPartners,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.tertiaryFixed,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
                amountValue: returnSummary?.pendingDistributorCount ?? 0,
                amountValueColor: colorScheme.onSecondaryContainer,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _buildSummaryCard(
                icon: Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF5F28D1),
                ),
                iconBgColor: Color(0xFF5F28D1).withAlpha((.08 * 255).round()),
                bgColor: colorScheme.surface,
                label: Text(
                  appText.completedToday,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.tertiaryFixed,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
                amountValue: returnSummary?.doneDeliveries ?? 0,
                amountValueColor: colorScheme.onSecondaryContainer,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required Icon icon,
    required Color iconBgColor,
    required Color bgColor,
    required Text label,
    required int amountValue,
    required Color amountValueColor,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.8, end: 1.0),
      duration: const Duration(milliseconds: 700),
      curve: Curves.elasticOut,
      builder: (context, scale, child) {
        double opacity = ((scale - 0.8) / (1.0 - 0.8)).clamp(0.0, 1.0);

        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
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
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Transform.translate(
                        offset: Offset(0, (1 - scale) * -25),
                        child: icon,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "$amountValue",
                      style: textTheme.titleLarge!.copyWith(
                        color: amountValueColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 12),
                    label,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
