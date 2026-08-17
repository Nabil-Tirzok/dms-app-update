import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/auth_info.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/pages/collection/collection_partner_info.dart';
import 'package:dms_app/pages/collection/invoice_list.dart';
import 'package:dms_app/providers/collection_provider.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/partnerlist_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/services/location_service.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class CollectionPartnerList extends ConsumerStatefulWidget {
  final LocationService locationService = LocationService();

  CollectionPartnerList({super.key});

  @override
  ConsumerState<CollectionPartnerList> createState() => _PartnerListState();
}

class _PartnerListState extends ConsumerState<CollectionPartnerList> {
  Timer? _debounce;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final filterData = [
    AppTopFilterData(label: "All", value: null),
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
    AppTopFilterData(label: "Overdue", value: "overdue"),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      final query = _searchController.text.trim();
      final role = _roleController.text.trim();
      _applyFilters(
        name: query.isEmpty ? null : query,
        role: role.isEmpty ? null : role,
      );
    });
  }

  void _applyFilters({String? name, String? role}) {
    final current = ref.read(distributorFilterProvider);
    final next;
    if (role == "overdue") {
      next = current.copyWith(name: name, isDue: true, appRole: null);
    } else {
      next = current.copyWith(name: name, appRole: role, isDue: false);
    }

    if (next == current) return;

    ref.read(distributorFilterProvider.notifier).state = next;
  }

  void _onRoleChanged(String? value) {
    _roleController.text = value ?? '';

    _applyFilters(
      name: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      role: value,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    PaginatedListState<PartnerDetailedInfo> distributorState = ref.watch(
      distributorListProvider,
    );

    final distributorNotifier = ref.read(distributorListProvider.notifier);

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.partnerSelection,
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
      body: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            distributorNotifier.reset();
            ref.invalidate(distributorFilterProvider);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),
              AppTextField(
                hint: "Search dealer or retailer",
                hintColor: colorScheme.secondaryFixedDim,
                hintFontWeight: FontWeight.w500,
                controller: _searchController,
                prefixIcon: Icon(Icons.search),
                prefixIconColor: colorScheme.tertiaryFixed,
                fillColor: colorScheme.surface,
                textColor: colorScheme.tertiaryFixed,
                borderRadius: 30,
              ),
              const SizedBox(height: 5),
              AppTopFilter(
                data: filterData,
                onSelected: (selectedAppTopItem) {
                  _onRoleChanged(selectedAppTopItem?.value);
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
              const SizedBox(height: 10),
              Expanded(
                child: _buildInfiniteList(
                  distributorState,
                  distributorNotifier,
                  appText,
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
    AppLocalizations appText,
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
      emptyWidget: _buildEmptyWidget(appText, colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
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
    LatLng? postion =
        (item.latitude != null &&
            item.longitude != null &&
            item.latitude != 0 &&
            item.longitude != 0)
        ? LatLng(item.latitude!, item.longitude!)
        : null;
    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          CollectionPartnerInfo(
            name: item.name ?? 'N/A',
            shopName: item.shopName ?? 'Unknown',
            address: item.address ?? 'N/A',
            btnColor: colorScheme.primary,
            role: item.depotType ?? "N/A",
            totalDueAmount: item.totalDueAmount,
            lastPaymentDate: item.lastPaymentDate,
            location: postion,
            locationService: widget.locationService,
            phone: item.mobile,
            onPressed: () {
              ref.read(registerPaymentProvider.notifier).setPartner(item);

              ref.read(collectionFilterProvider.notifier).state = ref
                  .read(collectionFilterProvider)
                  .copyWith(customerId: item.id?.toString());

              Navigator.of(context).push(ScaleRoute(page: InvoiceList()));
            },
          ),
          SizedBox(height: 7),
        ],
      ),
    );
  }
}
