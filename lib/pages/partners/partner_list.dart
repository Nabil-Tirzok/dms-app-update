import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/models/partner_filter.dart';
import 'package:dms_app/pages/order/secondary_retailer_list.dart';
import 'package:dms_app/pages/partners/partner_info.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/partnerlist_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/app_top_filter.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

class PartnerList extends ConsumerStatefulWidget {
  const PartnerList({super.key});

  @override
  ConsumerState<PartnerList> createState() => _PartnerListState();
}

class _PartnerListState extends ConsumerState<PartnerList> {
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _roleController = TextEditingController();
  final filterData = [
    AppTopFilterData(label: "All Partners", value: null),
    AppTopFilterData(label: "Dealer", value: "dealer"),
    AppTopFilterData(label: "Retailer", value: "retailer"),
    AppTopFilterData(label: "Workshop", value: "mechanic"),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(distributorFilterProvider.notifier).state =
          const DistributorFilter();
    });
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
    final next = current.copyWith(name: name, appRole: role);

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
          appText.partner,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: themeData.scaffoldBackgroundColor,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              hint: "Search by name",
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
          SinglePartnerPageInfo(
            shopName: item.shopName ?? 'Unknown',
            address: item.address ?? 'N/A',
            btnColor: colorScheme.secondary,
            role: item.appRole!,
            phone: item.mobile,
            phone2: item.additionalContact,
            location: postion,
            totalDueAmount: item.totalDueAmount,
            lastPaymentDate: item.lastPaymentDate,
            onPressed: () {
              Navigator.of(
                context,
              ).push(FadeRoute(page: const RetailerPartnerList()));
            },
          ),
          SizedBox(height: 7),
        ],
      ),
    );
  }
}
