import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/order_info.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/pages/order/product_catalog.dart';
import 'package:dms_app/pages/order/secondary_partner_info.dart';
import 'package:dms_app/providers/order_cart_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/partnerlist_provider.dart';
import 'package:dms_app/providers/dealer_dashboard_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/offline_dashboard_notice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class RetailerPartnerList extends ConsumerStatefulWidget {
  const RetailerPartnerList({super.key});

  @override
  ConsumerState<RetailerPartnerList> createState() => _PartnerListState();
}

class _PartnerListState extends ConsumerState<RetailerPartnerList> {
  Timer? _debounce;
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      final query = searchController.text.trim();
      final current = ref.read(distributorFilterProvider);
      final newName = query.isEmpty ? null : query;
      if (current.name == newName) return;
      ref.read(distributorFilterProvider.notifier).state = current.copyWith(
        name: newName,
        appRole: UserRole.retailer.value,
      );
      ref.read(distributorListProvider.notifier).reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final dashboardAsync = ref.watch(dealerDashboardProvider);
    final isOffline = dashboardAsync.value?.isOffline ?? false;

    final filter = ref.read(distributorFilterProvider);
    if (filter.appRole != UserRole.retailer.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(distributorFilterProvider.notifier).state = filter.copyWith(
          appRole: UserRole.retailer.value,
        );

        ref.read(distributorListProvider.notifier).reset();
      });
    }

    PaginatedListState<PartnerDetailedInfo> distributorState = ref.watch(
      distributorListProvider,
    );

    final distributorNotifier = ref.read(distributorListProvider.notifier);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          appText.createSecondaryOrder,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: colorScheme.surface,
        leadingWidth: 56,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colorScheme.primary),
          onPressed: () => {Navigator.of(context).pop()},
        ),
      ),
      body: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            ref.read(primarySaleCartProvider.notifier).clearSellerPartner();
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isOffline) const OfflineDashboardNotice(),
              Text(
                appText.selectRetailer,
                style: textTheme.headlineSmall!.copyWith(
                  color: colorScheme.primaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              AppTextField(
                hint: "Search retailer",
                hintColor: colorScheme.tertiaryFixed.withAlpha(
                  (.6 * 255).round(),
                ),
                controller: searchController,
                prefixIcon: Icon(Icons.search),
                prefixIconColor: colorScheme.tertiaryFixed,
                fillColor: themeData.scaffoldBackgroundColor,
                textColor: colorScheme.tertiaryFixed,
              ),
              const SizedBox(height: 10),

              Expanded(
                child: _buildInfiniteList(
                  distributorState,
                  distributorNotifier,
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
    PaginatedListState<PartnerDetailedInfo> distributorState,
    PaginatedListNotifier<PartnerDetailedInfo> distributorNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return InfiniteScrollList<PartnerDetailedInfo>(
      state: distributorState,
      onLoadMore: () {
        distributorNotifier.loadMore();
      },
      onRefresh: () {
        distributorNotifier.refresh();
      },
      itemBuilder: (context, item, index) {
        return _buildPartnerItem(context, item, colorScheme, textTheme);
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
            appText.noPartnersFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.partnersWillAppearOnceAdded,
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
    PartnerDetailedInfo item,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    LatLng? postion;
    if (item.latitude != null && item.longitude != null) {
      postion = (item.latitude != null && item.longitude != null)
          ? LatLng(item.latitude!, item.longitude!)
          : null;
    }

    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          SecondaryPartnerInfo(
            shopName: item.shopName ?? 'Unknown',
            address: item.address ?? 'N/A',
            btnColor: colorScheme.primary,
            role: item.depotType ?? "N/A",
            location: postion,
            phone: item.mobile,
            onPressed: () {
              ref
                  .read(primarySaleCartProvider.notifier)
                  .setPartner(
                    partnerId: item.id,
                    partner: item.name,
                    areaName: item.postcodeDisplay,
                    shopName: item.shopName,
                    address: item.address,
                    phone: item.mobile,
                    partnerRole: item.depotType,
                    areaId: item.postcodeId,
                    districtName: item.districtName,
                    saleType: SaleType.secondary,
                  );
              Navigator.of(
                context,
              ).push(FadeRoute(page: const ProductCatalog(isSecendary: true)));
            },
          ),
          SizedBox(height: 7),
        ],
      ),
    );
  }
}
