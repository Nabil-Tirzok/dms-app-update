import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/sale_order_filter.dart';
import 'package:dms_app/models/sale_order_info.dart';
import 'package:dms_app/pages/order/offline_order_drafts.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/sale_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:dms_app/widgets/download_file_button.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SaleOrderList extends ConsumerStatefulWidget {
  const SaleOrderList({super.key});

  @override
  ConsumerState<SaleOrderList> createState() => _SaleOrderListState();
}

class _SaleOrderListState extends ConsumerState<SaleOrderList> {
  final filterData = [
    AppTopFilterData(label: "All", value: null),
    ...SaleOrderState.values.map(
      (state) =>
          AppTopFilterData(label: state.displayValue, value: state.value),
    ),
  ];
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(saleOrderFilterProvider.notifier).state = SaleOrderFilter();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      final query = _searchController.text.trim();
      final state = _stateController.text.trim();
      _applyFilters(
        state: state.isEmpty ? null : state,
        query: query.isEmpty ? null : query,
      );
    });
  }

  void _applyFilters({String? state, String? query}) {
    final current = ref.read(saleOrderFilterProvider);
    final next = current.copyWith(state: state, orderName: query);

    if (next == current) return;

    ref.read(saleOrderFilterProvider.notifier).state = next;
  }

  void _onStateChanged(String? value) {
    _stateController.text = value ?? '';

    _applyFilters(state: value);
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    PaginatedListState<SaleOrder> saleOrderState = ref.watch(
      saleOrderListProvider,
    );

    final saleOrderNotifier = ref.read(saleOrderListProvider.notifier);

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.orders,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: themeData.scaffoldBackgroundColor,
        actions: [
          IconButton(
            tooltip: 'Offline order drafts',
            icon: const Icon(Icons.cloud_upload_outlined),
            onPressed: () {
              Navigator.of(
                context,
              ).push(FadeRoute(page: const OfflineOrderDrafts()));
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
        child: Column(
          children: [
            AppTextField(
              hint: "Search by order",
              hintColor: colorScheme.tertiaryFixed.withAlpha(
                (.6 * 255).round(),
              ),
              controller: _searchController,
              prefixIcon: Icon(Icons.search),
              prefixIconColor: colorScheme.tertiaryFixed,
              fillColor: themeData.scaffoldBackgroundColor,
              textColor: colorScheme.tertiaryFixed,
            ),
            const SizedBox(height: 2),
            AppTopFilter(
              data: filterData,
              onSelected: (selectedAppTopItem) {
                _onStateChanged(selectedAppTopItem?.value);
              },
              selectedBgColor: colorScheme.primary,
              nonSelectedBgColor: colorScheme.surface,
              selectedTextStyle: textTheme.bodyMedium!.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
              nonSelectedTextStyle: textTheme.bodyMedium!.copyWith(
                color: colorScheme.onSecondaryContainer,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            SizedBox(height: 20),
            Expanded(
              child: _buildInfiniteList(
                saleOrderState,
                saleOrderNotifier,
                colorScheme,
                textTheme,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfiniteList(
    PaginatedListState<SaleOrder> distributorState,
    PaginatedListNotifier<SaleOrder> distributorNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return InfiniteScrollList<SaleOrder>(
      state: distributorState,
      onLoadMore: () {
        distributorNotifier.loadMore();
      },
      onRefresh: () {
        distributorNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.all(4.0),
          child: _buildPartnerItem(context, item, colorScheme, textTheme),
        );
      },
      emptyWidget: _buildEmptyWidget(colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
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
            appText.noOrdersFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.ordersWillAppearOnceAdded,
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

  Widget _buildPartnerItem(
    BuildContext context,
    SaleOrder item,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          width: 0.8,
          color: colorScheme.secondaryFixedDim.withAlpha((.2 * 255).round()),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.08 * 255).round()),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "${appText.order} #${item.name ?? appText.unknown}",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: item.state?.color.withAlpha((.1 * 255).round()),
                ),
                child: Text(
                  item.state?.displayValue ?? appText.unknown,
                  style: textTheme.bodyMedium!.copyWith(
                    color: item.state?.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 5),
            ],
          ),
          SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: Text(
                  "Sale Type : ${item.saleType?.displayValue ?? appText.unknown}",
                  style: textTheme.bodySmall!.copyWith(
                    color: item.saleType?.color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),

              DownloadPdfButton(orderId: item.id!),
            ],
          ),
          SizedBox(height: 5),
          Text(
            item.partner?.shopName ?? appText.unknownShop,
            style: textTheme.bodyMedium!.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 5),
          Text(
            item.partner?.address ?? appText.unknownAddress,
            style: textTheme.bodyMedium!.copyWith(
              color: colorScheme.secondaryFixedDim,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.inventory_2,
                color: colorScheme.tertiaryFixed,
                size: 20,
              ),
              SizedBox(width: 5),
              Text(
                "${item.totalItem} Items",
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.tertiaryFixed,
                ),
              ),
              SizedBox(width: 10),
              Icon(
                Icons.shopping_bag,
                color: colorScheme.tertiaryFixed,
                size: 20,
              ),
              SizedBox(width: 5),
              Text(
                "${item.totalQuantity} Items",
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.tertiaryFixed,
                ),
              ),
              SizedBox(width: 10),
              Icon(Icons.payments, color: colorScheme.tertiaryFixed, size: 20),
              SizedBox(width: 6),
              Text(
                "৳${item.amountTotal?.toStringAsFixed(0)}",
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.tertiaryFixed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Text(
            IntlUtils.formatDeliveryDate(item.dateOrder) ?? "-|-|-",
            style: textTheme.bodyMedium!.copyWith(
              color: colorScheme.tertiaryFixed,
            ),
          ),
        ],
      ),
    );
  }
}
