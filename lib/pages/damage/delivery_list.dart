import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/delivery_filter.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/pages/damage/create_return.dart';
import 'package:dms_app/providers/delivery_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeliveryList extends ConsumerStatefulWidget {
  const DeliveryList({super.key});

  @override
  ConsumerState<DeliveryList> createState() => _DeliveryListState();
}

class _DeliveryListState extends ConsumerState<DeliveryList> {
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();
  final filterData = PickingStatus.values
      .map(
        (status) =>
            AppTopFilterData(label: status.displayValue, value: status.value),
      )
      .toList();
  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      final query = _searchController.text.trim();
      final status = _statusController.text.trim();

      _applyFilters(
        orderId: query.isEmpty ? null : query,
        status: status.isEmpty ? null : status,
      );
    });
  }

  void _applyFilters({String? orderId, String? status}) {
    final current = ref.read(deliveryFilterProvider);
    final next = current.copyWith(orderId: orderId, status: status);

    if (next == current) return;

    ref.read(deliveryFilterProvider.notifier).state = next;
  }

  void _onStatusChanged(String? value) {
    _statusController.text = value ?? '';

    _applyFilters(
      orderId: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      status: value,
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    PaginatedListState<Picking> deliveryState = ref.watch(deliveryListProvider);
    final deliveryNotifier = ref.read(deliveryListProvider.notifier);
    final DeliveryStateNotifier deliveryStateNotifier = ref.read(
      deliveryStateProvider.notifier,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.deliveries,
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
      backgroundColor: themeData.scaffoldBackgroundColor,
      body: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            ref.read(deliveryFilterProvider.notifier).state =
                DeliveryFilter.initial();
          }
        },
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(
            horizontal: 15.0,
            vertical: 15.0,
          ),
          child: Column(
            children: [
              AppTextField(
                hint: "Search delivery no.",
                hintColor: colorScheme.tertiaryFixed.withAlpha(
                  (.6 * 255).round(),
                ),
                controller: _searchController,
                prefixIcon: Icon(Icons.search),
                prefixIconColor: colorScheme.tertiaryFixed,
                fillColor: colorScheme.surface,
                textColor: colorScheme.tertiaryFixed,
                borderRadius: 25,
              ),
              AppTopFilter(
                data: filterData,
                onSelected: (selectedAppTopItem) {
                  _onStatusChanged(selectedAppTopItem?.value);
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
                  deliveryState,
                  deliveryNotifier,
                  deliveryStateNotifier,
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
    PaginatedListState<Picking> deliveryState,
    PaginatedListNotifier<Picking> deliveryNotifier,
    DeliveryStateNotifier deliveryStateNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return InfiniteScrollList<Picking>(
      state: deliveryState,
      onLoadMore: () {
        deliveryNotifier.loadMore();
      },
      onRefresh: () {
        deliveryNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2),
          child: _buildDeliveryItem(
            context,
            item,
            deliveryStateNotifier,
            colorScheme,
            textTheme,
          ),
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
            appText.noDeliveriesFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.deliveriesWillAppearOnceAdded,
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

  Widget _buildDeliveryItem(
    BuildContext context,
    Picking picking,
    DeliveryStateNotifier deliveryStateNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    AppLocalizations appText = AppLocalizations.of(context)!;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.08 * 255).round()),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.secondaryFixedDim.withAlpha(
                (.2 * 255).round(),
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.local_shipping, color: colorScheme.primary),
          ),
          SizedBox(width: 10),
          Expanded(
            // ✅ Add Expanded here
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      // Now this Expanded has bounded constraints
                      child: Text(
                        picking.reference ?? appText.unknownReference,
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8), // Add spacing between text and status
                    Container(
                      decoration: BoxDecoration(
                        color: picking.status?.color.withAlpha(
                          (0.2 * 255).round(),
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 5.0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: picking.status?.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4),
                          Text(
                            '${picking.status != null ? picking.status?.displayValue : ''}',
                            style: textTheme.bodySmall!.copyWith(
                              color: picking.status?.color,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 5),
                Text(
                  picking.partner?.shopName ?? appText.unknownShop,
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.secondaryFixedDim,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 5),
                Divider(),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: colorScheme.secondaryFixedDim,
                    ),
                    SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        IntlUtils.formatHumanReadableTimeFromString(
                              picking.deliveryDate,
                              Constants.mmMDdYyyySpaceDateFormat,
                            ) ??
                            'N/A',
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.secondaryFixedDim,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          ScaleRoute(page: CreateReturn(picking: picking)),
                        );
                      },
                      child: Text(
                        '${appText.details} >',
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.primaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
