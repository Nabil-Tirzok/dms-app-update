import 'dart:async';

import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/models/return_filter.dart';
import 'package:dms_app/pages/damage/delivery_list.dart';
import 'package:dms_app/providers/paginated_list_notifier.dart';
import 'package:dms_app/providers/return_provider.dart';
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

class ReturnList extends ConsumerStatefulWidget {
  const ReturnList({super.key});

  @override
  ConsumerState<ReturnList> createState() => _ReturnListState();
}

class _ReturnListState extends ConsumerState<ReturnList> {
  Timer? _debounce;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _pickingStatusController =
      TextEditingController();

  final filterData = [
    AppTopFilterData(label: "All", value: null),
    AppTopFilterData(
      label: PickingStatus.pending.returnValue,
      value: PickingStatus.pending.value,
    ),
    AppTopFilterData(
      label: PickingStatus.delivered.returnValue,
      value: PickingStatus.delivered.value,
    ),
    AppTopFilterData(
      label: PickingStatus.cancel.returnValue,
      value: PickingStatus.cancel.value,
    ),
  ];

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      final query = _searchController.text.trim();
      final status = _pickingStatusController.text.trim();
      _applyFilters(
        reference: query.isEmpty ? null : query,
        status: status.isEmpty ? null : status,
      );
    });
  }

  void _applyFilters({String? reference, String? status}) {
    final current = ref.read(returnFilterProvider);
    final next = current.copyWith(reference: reference, status: status);

    if (next == current) return;

    ref.read(returnFilterProvider.notifier).state = next;
  }

  void _onStatusChanged(String? value) {
    _pickingStatusController.text = value ?? '';

    _applyFilters(
      reference: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
      status: value,
    );
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(returnFilterProvider.notifier).state =
          const ReturnFilter.initial();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _pickingStatusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData themeData = Theme.of(context);
    ColorScheme colorScheme = themeData.colorScheme;
    TextTheme textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final PaginatedListState<Picking> pickingState = ref.watch(
      returnPaginatedListProvider,
    );
    final pickingNotifier = ref.read(returnPaginatedListProvider.notifier);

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
      floatingActionButton: FloatingActionButton(
        backgroundColor: colorScheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
        child: const Icon(Icons.add, size: 30),
        onPressed: () {
          Navigator.of(context).push(ScaleRoute(page: DeliveryList()));
        },
      ),
      backgroundColor: themeData.scaffoldBackgroundColor,
      body: GestureDetector(
        onTap: () {
          final focus = FocusScope.of(context);
          if (focus.focusedChild != null) focus.unfocus();
        },
        behavior: HitTestBehavior.translucent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              AppTextField(
                hint: "Search by delivery reference",
                hintColor: colorScheme.tertiaryFixed.withAlpha(
                  (.6 * 255).round(),
                ),
                borderRadius: 25,
                height: 45,
                controller: _searchController,
                prefixIcon: Icon(Icons.search),
                prefixIconColor: colorScheme.tertiaryFixed,
                fillColor: colorScheme.surface,
                textColor: colorScheme.tertiaryFixed,
              ),
              const SizedBox(height: 7),
              AppTopFilter(
                data: filterData,
                onSelected: (selectedAppTopItem) {
                  _onStatusChanged(selectedAppTopItem?.value);
                  FocusScope.of(context).unfocus();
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
                  pickingState,
                  pickingNotifier,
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
    PaginatedListState<Picking> pickingState,
    PaginatedListNotifier<Picking> pickingNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) {
        if (scrollNotification is ScrollStartNotification) {
          final focus = FocusScope.of(context);
          if (focus.focusedChild != null) focus.unfocus();
        }
        return false;
      },
      child: InfiniteScrollList<Picking>(
        state: pickingState,
        onLoadMore: () {
          pickingNotifier.loadMore();
        },
        onRefresh: () {
          pickingNotifier.refresh();
        },
        itemBuilder: (context, item, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0, horizontal: 2),
            child: _buildReturnItem(context, item, colorScheme, textTheme),
          );
        },
        emptyWidget: _buildEmptyWidget(colorScheme, textTheme),
        loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
      ),
    );
  }

  Widget _buildReturnItem(
    BuildContext context,
    Picking item,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    int itemCount = item.deliveryLines?.length ?? 0;
    String itemString = itemCount > 1 ? "items" : "item";
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border(
          left: BorderSide(
            color: colorScheme.secondaryFixedDim.withAlpha((0.2 * 255).round()),
            width: 1.2,
          ),
          right: BorderSide(
            color: colorScheme.secondaryFixedDim.withAlpha((0.2 * 255).round()),
            width: 1.2,
          ),
          bottom: BorderSide(
            color: colorScheme.secondaryFixedDim.withAlpha((0.2 * 255).round()),
            width: 1.7,
          ),
        ),

        color: colorScheme.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.reference ?? appText.unknownReference,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: item.status?.returnTextColor.withAlpha(
                    (0.2 * 255).round(),
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: item.status?.returnTextColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 5),
                    Text(
                      item.status?.returnValue ?? "",
                      style: textTheme.bodySmall!.copyWith(
                        color: item.status?.returnTextColor,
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
            IntlUtils.formatHumanReadableTimeFromString(
                  item.statusUpdatedAt,
                  Constants.mmMDdYYYYTimeDateFormat,
                ) ??
                "",
            style: textTheme.bodySmall!.copyWith(
              color: colorScheme.secondaryFixedDim,
              fontSize: 10,
            ),
          ),

          SizedBox(height: 5),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.secondaryFixedDim.withAlpha(
                    (.15 * 255).round(),
                  ),
                ),
                child: Icon(
                  Icons.inventory,
                  color: colorScheme.secondaryFixedDim,
                  size: 20,
                ),
              ),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appText.deliveryNo,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    item.sourceDocument == null
                        ? ""
                        : item.sourceDocument!.startsWith('Return of ')
                        ? item.sourceDocument!.replaceFirst('Return of ', '')
                        : item.sourceDocument!,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 5),
          Divider(),
          SizedBox(height: 5),
          Text(
            "$itemCount $itemString ${appText.requestedForReturn}",
            style: textTheme.bodySmall!.copyWith(
              color: colorScheme.secondaryFixedDim,
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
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
            appText.noReturnsFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.returnsWillAppearOnceAdded,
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
