import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/promotion.dart';
import 'package:dms_app/models/promotion_filter.dart';
import 'package:dms_app/pages/promotions/promotion_detail.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/promotion_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/top_menu_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PromotionList extends ConsumerStatefulWidget {
  const PromotionList({super.key});

  @override
  ConsumerState<PromotionList> createState() => _PromotionListState();
}

class _PromotionListState extends ConsumerState<PromotionList> {
  final TextEditingController _statusController = TextEditingController();
  final TextEditingController _partnerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _statusController.text = PromotionStatus.active.value!;
    _partnerController.text = 'all';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(promotionFilterProvider.notifier).state = PromotionFilter(
        status: PromotionStatus.active.value,
        targetPartner: 'all',
      );
    });
  }

  @override
  void dispose() {
    _statusController.dispose();
    _partnerController.dispose();
    super.dispose();
  }

  List<AppTopFilterData> _roleToFilterData() {
    return [
      AppTopFilterData(label: "All Partners", value: 'all'),
      AppTopFilterData(
        label: UserRole.dealer.displayName,
        value: UserRole.dealer.value,
      ),
      AppTopFilterData(
        label: UserRole.retailer.displayName,
        value: UserRole.retailer.value,
      ),
      AppTopFilterData(
        label: UserRole.mechanic.displayName,
        value: UserRole.mechanic.value,
      ),
    ];
  }

  List<TabItem> getStatuses(PromotionSummary summary) {
    return [
      TabItem(
        label:
            "${PromotionStatus.active.displayValue} (${summary.active ?? 0})",
        mark: PromotionStatus.active.value!,
      ),
      TabItem(
        label:
            "${PromotionStatus.upcoming.displayValue} (${summary.upcoming ?? 0})",
        mark: PromotionStatus.upcoming.value!,
      ),
      TabItem(
        label: PromotionStatus.expired.displayValue,
        mark: PromotionStatus.expired.value!,
      ),
    ];
  }

  void _onStatusChanged(String? value) {
    _statusController.text = value ?? '';

    _applyFilters(
      status: value,
      targetPartner: _partnerController.text.isEmpty
          ? null
          : _partnerController.text,
    );
  }

  void _onPartnerChanged(String? value) {
    _partnerController.text = value ?? '';

    _applyFilters(
      targetPartner: value,
      status: _statusController.text.isEmpty ? null : _statusController.text,
    );
  }

  void _applyFilters({String? status, String? targetPartner}) {
    final current = ref.read(promotionFilterProvider);
    final next = current.copyWith(status: status, targetPartner: targetPartner);

    if (next == current) return;

    ref.read(promotionFilterProvider.notifier).state = next;
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final PaginatedListState<Promotion> promotionState = ref.watch(
      promotionPaginatedListProvider,
    );
    final promotionNotifier = ref.watch(
      promotionPaginatedListProvider.notifier,
    );
    final PromotionSummary promotionSummary = ref.watch(
      promotionSummaryProvider,
    );

    return SafeArea(
      child: Scaffold(
        backgroundColor: themeData.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            appText.promotionListHeader,
            style: textTheme.headlineMedium!.copyWith(
              color: colorScheme.primary,
              fontSize: 18,
            ),
          ),
          leadingWidth: 56,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: colorScheme.primary),
            onPressed: () => Navigator.of(context).pop(),
          ),
          backgroundColor: themeData.scaffoldBackgroundColor,
        ),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          child: Column(
            children: [
              AppTopFilter(
                data: _roleToFilterData(),
                onSelected: (appTopFilterData) {
                  _onPartnerChanged(appTopFilterData?.value);
                },
                selectedValue: _partnerController.text.isEmpty
                    ? null
                    : _partnerController.text,
                selectedBgColor: colorScheme.primary,
                nonSelectedBgColor: colorScheme.surface,
                selectedTextStyle: textTheme.bodySmall!.copyWith(
                  color: colorScheme.surface,
                  fontWeight: FontWeight.w800,
                ),
                nonSelectedTextStyle: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              SizedBox(height: 12),
              Divider(
                color: colorScheme.secondaryFixedDim.withAlpha(
                  (.3 * 255).round(),
                ),
                thickness: 1.5,
              ),
              Tabs(
                tabs: getStatuses(promotionSummary),
                initialIndex: 0,
                onTabSelected: (cat) {
                  _onStatusChanged(cat.mark);
                },
                bgColor: colorScheme.surface,
                labelColor: colorScheme.primary,
                underlineTabColor: colorScheme.primary,
                unselectedColor: colorScheme.secondaryFixedDim,
              ),

              SizedBox(height: 12),

              Expanded(
                child: _buildInfiniteList(
                  promotionState,
                  promotionNotifier,
                  colorScheme,
                  textTheme,
                  appText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfiniteList(
    PaginatedListState<Promotion> promotionState,
    PaginatedListNotifier<Promotion> promotionNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return InfiniteScrollList<Promotion>(
      state: promotionState,
      onLoadMore: () {
        promotionNotifier.loadMore();
      },
      onRefresh: () {
        promotionNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2),
          child: _buildPromotionItem(
            context,
            item,
            colorScheme,
            textTheme,
            appText,
          ),
        );
      },
      emptyWidget: _buildEmptyWidget(appText, colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildPromotionItem(
    BuildContext context,
    Promotion promotion,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    if (promotion.targetPartner == null && !promotion.isForAllPartner!) {
      return SizedBox.shrink();
    }

    final start = IntlUtils.formatHumanReadableTimeFromString(
      promotion.startDate,
      Constants.mmMDdYyyySpaceDateFormat,
    );

    String targetPartner = promotion.isForAllPartner == true
        ? "All Partners"
        : promotion.targetPartner?.displayName ?? "Unknown";

    Color targetPartnerColor = promotion.isForAllPartner == true
        ? colorScheme.tertiaryFixed
        : UserRole.getRoleColor(promotion.targetPartner!);

    final end = IntlUtils.formatHumanReadableTimeFromString(
      promotion.endDate,
      Constants.mmMDdYyyySpaceDateFormat,
    );
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.all(Radius.circular(12)),
        border: Border.all(
          color: colorScheme.secondaryFixedDim.withAlpha((.2 * 255).round()),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: targetPartnerColor.withAlpha((.2 * 255).round()),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        "$targetPartner ${appText.offer}",
                        style: textTheme.bodySmall!.copyWith(
                          color: targetPartnerColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      "ID: #${promotion.promotionCode ?? appText.unknownReference}",
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 5),

                Text(
                  promotion.name ?? appText.unknown,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 8),

                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: colorScheme.secondaryFixedDim,
                    ),

                    SizedBox(width: 4),

                    Text(
                      "$start - $end",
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
          Divider(
            height: 0,
            thickness: 1.5,
            color: promotion.status?.color.withAlpha((.2 * 255).round()),
          ),
          InkWell(
            onTap: () {
              Navigator.of(
                context,
              ).push(ScaleRoute(page: PromotionDetails(promotion: promotion)));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              decoration: BoxDecoration(
                color: promotion.status?.bgColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Benefit: ${promotion.description ?? appText.noPromotionDetails}",
                      style: textTheme.bodyMedium!.copyWith(
                        color: promotion.status?.color,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  Icon(
                    Icons.arrow_forward_ios_sharp,
                    size: 16,
                    color: promotion.status?.color,
                  ),
                ],
              ),
            ),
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
            Icons.local_offer,
            size: 64,
            color: colorScheme.onSecondaryContainer.withAlpha(
              (.3 * 255).round(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            appText.noPromotionsFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.promotionWillAppearHereOnceAdded,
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
