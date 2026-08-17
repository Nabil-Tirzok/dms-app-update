import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/visit_end_response.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/models/visit_plan_state.dart';
import 'package:dms_app/pages/vistiplan/area_in_visit.dart';
import 'package:dms_app/pages/vistiplan/create_visit.dart';
import 'package:dms_app/pages/vistiplan/in_visit.dart';
import 'package:dms_app/pages/vistiplan/visit_plan.dart';
import 'package:dms_app/pages/vistiplan/visit_summary.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/visit_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VisitHome extends ConsumerStatefulWidget {
  const VisitHome({super.key});

  @override
  ConsumerState<VisitHome> createState() => _VisitHomeState();
}

class _VisitHomeState extends ConsumerState<VisitHome> {
  final TextEditingController _statusController = TextEditingController();

  final List<AppTopFilterData> _statusList = VisitStatus.values
      .map(
        (status) =>
            AppTopFilterData(label: status.displayValue, value: status.value),
      )
      .toList();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final filter = ref.read(visitHomeFilterProvider);

      if (filter.visitDate == null) {
        ref.read(visitHomeFilterProvider.notifier).state = filter.copyWith(
          visitDate: DateTime.now(),
        );
      }
    });
  }

  @override
  void dispose() {
    _statusController.dispose();
    super.dispose();
  }

  void _onStatusChanged(String? value) {
    _statusController.text = value ?? '';

    _applyFilters(status: value);
  }

  void _applyFilters({String? status}) {
    final current = ref.read(visitHomeFilterProvider);
    final next = current.copyWith(status: status);

    if (next == current) return;

    ref.read(visitHomeFilterProvider.notifier).state = next;
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final visitSummaryAsync = ref.watch(visitSummaryProvider);
    final PaginatedListState<Visit> visitState = ref.watch(
      visitHomeListProvider,
    );
    final PaginatedListNotifier<Visit> visitNotifier = ref.read(
      visitHomeListProvider.notifier,
    );
    final currentFilter = ref.watch(visitHomeFilterProvider);
    final selectedStatus = currentFilter.status;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.yourVisits,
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
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 15),
        child: visitSummaryAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(
            child: Text(
              appText.failedToLoadSummary,
              style: textTheme.bodyLarge!.copyWith(color: colorScheme.error),
            ),
          ),
          data: (data) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      icon: Icon(Icons.assignment, color: Colors.blue.shade600),
                      bgColor: colorScheme.surface,
                      label: Text(
                        appText.plannedVisits,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                        ),
                      ),
                      title: Text(
                        appText.total,
                        style: textTheme.titleMedium!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      amountValue: data.totalPlans ?? 0,
                      amountValueColor: colorScheme.onSecondaryContainer,
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      icon: Icon(Icons.check_circle, color: Colors.green),
                      bgColor: colorScheme.surface,
                      label: Text(
                        appText.completed,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                        ),
                      ),
                      title: Text(
                        appText.done,
                        style: textTheme.titleMedium!.copyWith(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      amountValue: data.donePlans ?? 0,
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
                        Icons.access_time_filled,
                        color: Colors.orange,
                      ),
                      bgColor: colorScheme.surface,
                      label: Text(
                        appText.remaining,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                        ),
                      ),
                      title: Text(
                        appText.pending,
                        style: textTheme.titleMedium!.copyWith(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      amountValue: data.pendingPlans ?? 0,
                      amountValueColor: colorScheme.onSecondaryContainer,
                      colorScheme: colorScheme,
                      textTheme: textTheme,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _buildSummaryCard(
                      icon: Icon(Icons.error, color: Colors.red),
                      bgColor: colorScheme.surface,
                      label: Text(
                        appText.actionNeeded,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                        ),
                      ),
                      title: Text(
                        appText.missed,
                        style: textTheme.titleMedium!.copyWith(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      amountValue: data.missedPlans ?? 0,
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
                    child: AppButton(
                      label: appText.createVisit,
                      icon: Icons.add,
                      bgColor: colorScheme.primary,
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          ScaleRoute(page: VisitPlanCreate()),
                        );

                        if (result == true) {
                          visitNotifier.refresh();
                        }
                      },
                      borderRadius: BorderRadius.circular(30),
                      textStyle: textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: AppButton(
                      label: appText.visitPlan,
                      icon: Icons.event_note_sharp,
                      bgColor: colorScheme.surface,
                      textStyle: textTheme.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textColor: colorScheme.primary,
                      onPressed: () async => {
                        await Navigator.of(
                          context,
                        ).push(ScaleRoute(page: VisitPlan())),
                        ref.invalidate(visitSummaryProvider),
                      },
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10),

              Text(
                appText.yourItinerary,
                style: textTheme.bodyLarge!.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),

              SizedBox(height: 10),

              AppTopFilter(
                data: _statusList,
                selectedValue: selectedStatus,
                onSelected: (appTopFilterData) {
                  _onStatusChanged(appTopFilterData?.value);
                },
                selectedBgColor: colorScheme.primary,
                nonSelectedBgColor: colorScheme.surface,
                selectedTextStyle: textTheme.bodySmall!.copyWith(
                  color: colorScheme.surface,
                ),
                nonSelectedTextStyle: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                ),
                borderRadius: BorderRadius.circular(12),
              ),

              SizedBox(height: 10),

              Expanded(
                child: _buildInfiniteList(
                  visitState,
                  visitNotifier,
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
    PaginatedListState<Visit> visitState,
    PaginatedListNotifier<Visit> visitNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return InfiniteScrollList<Visit>(
      state: visitState,
      onLoadMore: () {
        visitNotifier.loadMore();
      },
      onRefresh: () {
        visitNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2),
          child: _buildVisitItem(
            context,
            item,
            visitNotifier,
            colorScheme,
            textTheme,
          ),
        );
      },
      emptyWidget: _buildEmptyWidget(colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildVisitItem(
    BuildContext context,
    Visit visit,
    PaginatedListNotifier<Visit> visitNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    final action = visitStatus[visit.status] ?? defaultVisitStatusAction;
    final isLoading = ref.watch(visitActionLoadingProvider(visit.id!));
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
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
        border: visit.status == VisitStatus.started
            ? Border(left: BorderSide(color: colorScheme.primary, width: 4))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.08 * 255).round()),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  shopName ?? appText.unknownShop,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 10),
              Text(
                IntlUtils.formatHumanReadableTimeFromString(
                      visit.startTime,
                      Constants.hhMMDateFormat,
                    ) ??
                    "-",
                style: textTheme.bodySmall!.copyWith(
                  color: visit.status?.timeColor,
                  fontWeight: FontWeight.w600,
                  decoration: visit.status == VisitStatus.done
                      ? TextDecoration.lineThrough
                      : null,
                  decorationColor: visit.status?.timeColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 3),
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
          Row(
            children: [
              Icon(
                Icons.location_on,
                size: 18,
                color: colorScheme.secondaryFixedDim,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  address ?? appText.unknownAddress,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AppButton(
                label: "",
                height: 40,
                width: 65,
                icons: action.icon,
                borderRadius: BorderRadius.circular(25),
                textStyle: textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textColor: action.textColor,
                bgColor: action.bgColor,
                loading: isLoading,
                loaderColor: action.textColor,
                onPressed: () async {
                  ref
                          .read(visitActionLoadingProvider(visit.id!).notifier)
                          .state =
                      true;
                  try {
                    if (visit.status == VisitStatus.approved ||
                        visit.status == VisitStatus.started) {
                      if (visit.visitTargetType == VisitTargetType.partner &&
                          visit.status == VisitStatus.started &&
                          !ref.watch(visitPlanStateProvider).isCheckedIn) {
                        CustomSnackBar.showError(
                          context,
                          appText.visitPlanCaptureImage,
                        );
                        return;
                      }
                      final result = await action.callback(
                        visit.id!,
                        ref.read(authProvider).token,
                      );

                      if (result.isSuccess) {
                        CustomSnackBar.showSuccess(
                          context,
                          result.errorMessage ??
                              action.successMessage ??
                              "Action completed successfully",
                        );

                        if (action is VisitStatusAction<VisitEndResponse>) {
                          final VisitEndResponse response = result.data;
                          Navigator.of(context).push(
                            ScaleRoute(
                              page: VisitStatusSummary(
                                visit: visit,
                                visitResponse: response,
                              ),
                            ),
                          );
                        }
                        ref
                            .read(visitPlanStateProvider.notifier)
                            .update((state) => VisitPlanState.initial());
                      } else {
                        CustomSnackBar.showError(
                          context,
                          result.errorMessage ??
                              action.failedMessage ??
                              "Action failed",
                        );
                      }

                      visitNotifier.refresh();
                      ref.invalidate(dashboardVisitListProvider);
                    } else {
                      await Navigator.of(context).push(
                        ScaleRoute(page: VisitStatusSummary(visit: visit)),
                      );
                    }
                  } catch (e) {
                    if (visit.status == VisitStatus.started ||
                        visit.status == VisitStatus.draft) {
                      CustomSnackBar.showError(
                        context,
                        action.failedMessage ?? "Action failed",
                      );
                    }
                  } finally {
                    ref
                            .read(
                              visitActionLoadingProvider(visit.id!).notifier,
                            )
                            .state =
                        false;
                  }
                },
              ),
              visit.status == VisitStatus.started
                  ? SizedBox(width: 10)
                  : SizedBox.shrink(),
              visit.status == VisitStatus.started
                  ? Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorScheme.primary,
                      ),
                      child: InkWell(
                        onTap: () => {
                          visit.visitTargetType == VisitTargetType.partner
                              ? Navigator.of(
                                  context,
                                ).push(ScaleRoute(page: InVisit(visit: visit)))
                              : Navigator.of(context).push(
                                  ScaleRoute(page: AreaInVisit(visit: visit)),
                                ),
                        },
                        child: Icon(
                          Icons.directions_walk,
                          color: colorScheme.surface,
                        ),
                      ),
                    )
                  : SizedBox.shrink(),
            ],
          ),
          SizedBox(height: 5),
          Divider(),
          SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: visit.status?.color.withAlpha((.15 * 255).round()),
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                child: Text(
                  visit.status?.displayValue ?? appText.unknown,
                  style: textTheme.bodySmall!.copyWith(
                    color: visit.status?.color,
                  ),
                ),
              ),
              Text(
                IntlUtils.formatHumanReadableTimeFromString(
                      visit.startTime,
                      Constants.ddMmYyDateFormat,
                    ) ??
                    "-",
                style: textTheme.bodySmall!.copyWith(
                  color: visit.status?.timeColor,
                  fontWeight: FontWeight.w600,
                  decoration: visit.status == VisitStatus.done
                      ? TextDecoration.lineThrough
                      : null,
                  decorationColor: visit.status?.timeColor,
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
            appText.noVisitPlansForToday,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.visitPlanWillAppearOnceAdded,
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

  Widget _buildSummaryCard({
    required Icon icon,
    required Color bgColor,
    required Text label,
    required Text title,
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
                borderRadius: BorderRadius.circular(35),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        title,
                        // Icon slides down as card pops
                        Transform.translate(
                          offset: Offset(0, (1 - scale) * -25),
                          child: icon,
                        ),
                      ],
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
