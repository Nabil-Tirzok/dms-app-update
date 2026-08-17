import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/delivery_filter.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/pages/delivery/delivery_details.dart';
import 'package:dms_app/pages/delivery/delivery_info.dart';
import 'package:dms_app/providers/delivery_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_button.dart';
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

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _statusController.dispose();
    super.dispose();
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

    final filterData = PickingStatus.values
        .map(
          (status) =>
              AppTopFilterData(label: status.displayValue, value: status.value),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.deliveryOrderList,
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
                hint: "Search by Order ID",
                hintColor: colorScheme.tertiaryFixed.withAlpha(
                  (.6 * 255).round(),
                ),
                controller: _searchController,
                prefixIcon: Icon(Icons.search),
                prefixIconColor: colorScheme.tertiaryFixed,
                fillColor: colorScheme.surface,
                textColor: colorScheme.tertiaryFixed,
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
    final address = picking.partner?.address;
    final sellerAddress = picking.secondarySellerAddress
        ?.replaceAll('\n', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final deliveryDate = picking.deliveryDate;

    final bool isPendingOrPartial =
        picking.status == PickingStatus.partial ||
        picking.status == PickingStatus.pending;

    final bool isExpired =
        isPendingOrPartial &&
        deliveryDate != null &&
        deliveryDate.isBefore(DateTime.now().subtract(const Duration(days: 1)));

    final bool shouldProceedPod =
        (picking.status != PickingStatus.delivered &&
        picking.status != PickingStatus.cancel);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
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
            children: [
              Text(
                '${picking.reference}',
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  color: picking.status?.color.withAlpha((0.2 * 255).round()),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 5.0,
                ),
                child: Text(
                  '${picking.status != null ? picking.status?.displayValue : ''}',
                  style: textTheme.bodySmall!.copyWith(
                    color: picking.status?.color,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                appText.orderId,
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer.withAlpha(
                    (.7 * 255).round(),
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  picking.sourceDocument ?? '',
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSecondaryContainer.withAlpha(
                      (.7 * 255).round(),
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                "${appText.partner}:",
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer.withAlpha(
                    (.7 * 255).round(),
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  picking.partner?.shopName ?? '',
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSecondaryContainer.withAlpha(
                      (.7 * 255).round(),
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                "${appText.address}:",
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer.withAlpha(
                    (.7 * 255).round(),
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: Text(
                  (address != null && address.isNotEmpty) ? address : 'N/A',
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSecondaryContainer.withAlpha(
                      (.7 * 255).round(),
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Text(
                "${appText.deliveryDate}:",
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.onSecondaryContainer.withAlpha(
                    (.7 * 255).round(),
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 5),
              Text(
                IntlUtils.formatHumanReadableTimeFromString(
                      picking.deliveryDate,
                      Constants.ddMmmmYyyyDateFormat,
                    ) ??
                    'N/A',
                style: textTheme.bodySmall!.copyWith(
                  color: isExpired
                      ? Colors.red.shade700
                      : colorScheme.onSecondaryContainer.withAlpha(
                          (.7 * 255).round(),
                        ),
                  fontWeight: isExpired ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
          SizedBox(height: 2),
          const Divider(thickness: 1.5),
          SizedBox(height: 4),
          Row(
            children: [
              Text(
                "৳${picking.totalAmount?.toStringAsFixed(2)}",
                style: textTheme.bodyLarge!.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              AppButton(
                label: shouldProceedPod
                    ? appText.deliverNow
                    : appText.seeDetails,
                textStyle: textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                bgColor: shouldProceedPod
                    ? colorScheme.primary
                    : colorScheme.onSecondaryContainer.withAlpha(
                        (.8 * 255).round(),
                      ),
                width: 120,
                height: 30,
                borderRadius: BorderRadius.circular(25),
                onPressed: () {
                  if (!shouldProceedPod) {
                    Navigator.of(
                      context,
                    ).push(ScaleRoute(page: DeliveryInfo(picking: picking)));
                  } else {
                    deliveryStateNotifier.setPicking(
                      pickingId: picking.id!,
                      partner: picking.partner,
                      lines: picking.deliveryLines,
                      sellerName: picking.secondarySellerName,
                      sellerId: picking.secondarySellerId,
                      sellerShopName: picking.secondaryShopName,
                      sellerAddress: sellerAddress,
                    );
                    Navigator.of(
                      context,
                    ).push(FadeRoute(page: DeliveryDetails()));
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
