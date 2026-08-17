import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/visit_end_response.dart';
import 'package:dms_app/models/visit_info.dart';
import 'package:dms_app/models/visit_plan_state.dart';
import 'package:dms_app/pages/vistiplan/area_in_visit.dart';
import 'package:dms_app/pages/vistiplan/create_visit.dart';
import 'package:dms_app/pages/vistiplan/in_visit.dart';
import 'package:dms_app/pages/vistiplan/visit_summary.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/visit_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/string_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:dms_app/widgets/horizontal_date_picker.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VisitPlan extends ConsumerStatefulWidget {
  const VisitPlan({super.key});

  @override
  ConsumerState<VisitPlan> createState() => _VisitPlanState();
}

class _VisitPlanState extends ConsumerState<VisitPlan> {
  final TextEditingController _statusController = TextEditingController();
  DateTime _visitDate = DateTime.now();

  final List<AppTopFilterData> _statusList = VisitStatus.values
      .map(
        (status) =>
            AppTopFilterData(label: status.displayValue, value: status.value),
      )
      .toList();

  @override
  void initState() {
    super.initState();
    // Apply initial filter with today's date
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _applyFilters();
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

  void _onDateChanged(DateTime date) {
    setState(() {
      _visitDate = date;
    });
    _applyFilters(status: _statusController.text, visitDate: date);
  }

  void _forceUpdateWithCurrentState() {
    _applyFilters(force: true);
  }

  void _applyFilters({
    String? status,
    DateTime? visitDate,
    bool force = false,
  }) {
    final current = ref.read(visitFilterProvider);

    final nextDate = visitDate ?? _visitDate;

    final next = current.copyWith(status: status, visitDate: nextDate);

    if (next == current) {
      if (force) {
        ref.invalidate(visitListProvider);
      }
      return;
    }

    ref.read(visitFilterProvider.notifier).state = next;
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    final PaginatedListState<Visit> visitState = ref.watch(visitListProvider);
    final PaginatedListNotifier<Visit> visitNotifier = ref.read(
      visitListProvider.notifier,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.visitPlan,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: colorScheme.surface,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: colorScheme.secondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
        child: const Icon(Icons.add, size: 30),
        onPressed: () async {
          final bool? created = await Navigator.of(
            context,
          ).push<bool>(ScaleRoute<bool>(page: const VisitPlanCreate()));

          debugPrint("Returned from VisitPlanCreate: $created");

          if (created == true) {
            _forceUpdateWithCurrentState();
          }
        },
      ),
      backgroundColor: colorScheme.surface,
      body: Column(
        children: [
          // Date Picker
          Container(
            color: colorScheme.surface,
            child: HorizontalDatePicker(
              initialDate: _visitDate,
              daysBeforeToday: 30,
              daysAfterToday: 30,
              onDateSelected: _onDateChanged, // Connected to filter
            ),
          ),

          // Status Filter
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
            child: AppTopFilter(
              data: _statusList,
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
          ),

          const SizedBox(height: 10),

          // Visit List
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              child: _buildInfiniteList(
                visitState,
                visitNotifier,
                colorScheme,
                textTheme,
                appText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfiniteList(
    PaginatedListState<Visit> visitState,
    PaginatedListNotifier<Visit> visitNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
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
            colorScheme,
            textTheme,
            appText,
          ),
        );
      },
      emptyWidget: _buildEmptyWidget(appText, colorScheme, textTheme),
      loadingWidget: const Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildVisitItem(
    BuildContext context,
    Visit visit,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    UserRole? appRole = visit.partnerInfo?.appRole;
    final action = visitStatus[visit.status] ?? defaultVisitStatusAction;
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
        children: [
          Row(
            children: [
              if (appRole != null &&
                  visit.visitTargetType == VisitTargetType.partner)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: UserRole.getRoleColor(
                      appRole,
                    ).withAlpha((.15 * 255).round()),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(
                    appRole.iconData,
                    color: UserRole.getRoleColor(appRole),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withAlpha((.15 * 255).round()),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Icon(Icons.map, color: colorScheme.primary),
                ),

              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            shopName ?? appText.unknownShop,
                            style: textTheme.bodyLarge!.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: visit.status?.color.withAlpha(
                              (.15 * 255).round(),
                            ),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          child: Text(
                            visit.status?.displayValue ?? appText.unknown,
                            style: textTheme.bodySmall!.copyWith(
                              color: visit.status?.color,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                    SizedBox(height: 5),
                    if (appRole != null &&
                        visit.visitTargetType == VisitTargetType.partner)
                      Text(
                        appRole.displayName,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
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
              SizedBox(width: 10),
              Container(
                decoration: BoxDecoration(
                  color: colorScheme.secondaryFixedDim.withAlpha(
                    (.1 * 255).round(),
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 5,
                  horizontal: 12,
                ),
                child: Row(
                  children: [
                    visit.status != VisitStatus.done
                        ? Icon(
                            Icons.watch_later,
                            color: colorScheme.secondary,
                            size: 18,
                          )
                        : Icon(
                            Icons.check_circle,
                            color: colorScheme.secondaryFixedDim,
                            size: 18,
                          ),
                    SizedBox(width: 5),
                    Text(
                      visit.expectedTime == null
                          ? "-:--"
                          : doubleToAmPm(visit.expectedTime!),
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        decoration: visit.status == VisitStatus.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 5),
          Row(
            children: [
              Icon(
                Icons.location_on,
                color: colorScheme.secondaryFixedDim,
                size: 18,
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
          SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.start,
              children:
                  visit.visitPurpose?.map((purpose) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 3,
                        horizontal: 9,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        color: colorScheme.secondaryFixedDim.withAlpha(
                          (.2 * 255).round(),
                        ),
                      ),
                      child: Text(
                        purpose,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    );
                  }).toList() ??
                  [],
            ),
          ),
          SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: action.message,
                  icons: action.icon,
                  height: 45,
                  bgColor: action.bgColor,
                  borderRadius: BorderRadius.circular(35),
                  textColor: action.textColor,
                  onPressed: () async {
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
                            VisitEndResponse response = result.data;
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
                      } else {
                        await Navigator.of(context).push(
                          ScaleRoute(page: VisitStatusSummary(visit: visit)),
                        );
                      }
                      _forceUpdateWithCurrentState();
                      ref.invalidate(dashboardVisitListProvider);
                    } catch (e) {
                      if (visit.status == VisitStatus.started ||
                          visit.status == VisitStatus.draft) {
                        CustomSnackBar.showError(
                          context,
                          action.failedMessage!,
                        );
                      }
                    }
                  },
                ),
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
        ],
      ),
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
            appText.noVisitPlanFound,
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
}
