import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/partner.dart';
import 'package:dms_app/models/product_stock.dart';
import 'package:dms_app/models/stock_filter.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/order_cart_provider.dart';
import 'package:dms_app/providers/partnerlist_provider.dart';
import 'package:dms_app/providers/stock_provider.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/reload.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:dms_app/widgets/top_menu_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

class SrInventory extends ConsumerStatefulWidget {
  final bool showBackButton;

  const SrInventory({super.key, this.showBackButton = true});

  @override
  ConsumerState<SrInventory> createState() => _SrInventoryState();
}

class _SrInventoryState extends ConsumerState<SrInventory> {
  TabItem? _selectedCategory;
  int? selectedCategoryId;
  PartnerDetailedInfo? _selectedPartner;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.invalidate(catalogsProvider);
      final catalogs = ref.read(catalogsProvider);

      catalogs.whenData((items) {
        if (items.isNotEmpty) {
          final initialId = items.first.id;
          setState(() {
            selectedCategoryId = initialId;
            _selectedCategory = TabItem(
              mark: initialId.toString(),
              label: items.first.name,
            );
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    PaginatedListState<ProductStock> productStockState = ref.watch(
      srStockProvider,
    );
    final productStockNotifier = ref.read(srStockProvider.notifier);

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.currentInventory,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: themeData.scaffoldBackgroundColor,
        leadingWidth: widget.showBackButton ? 56 : 0,
        leading: widget.showBackButton
            ? IconButton(
                icon: Icon(Icons.arrow_back, color: colorScheme.primary),
                onPressed: () => Navigator.of(context).pop(),
              )
            : null,
      ),
      body: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            ref.read(srStockFilterProvider.notifier).state =
                const StockFilter.initial();
          }
        },
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: TypeAheadField<PartnerDetailedInfo>(
                debounceDuration: const Duration(milliseconds: 1000),

                suggestionsCallback: (pattern) async {
                  final query = pattern.trim();

                  if (query.isEmpty) {
                    setState(() => _selectedPartner = null);
                    return <PartnerDetailedInfo>[];
                  }

                  try {
                    final authInfo = ref.read(authProvider);
                    final repo = ref.read(distributorRepositoryProvider);

                    final response = await repo.fetchDistributors(
                      token: authInfo.token,
                      name: query,
                      withMechanic: false,
                    );

                    return response.items;
                  } catch (e) {
                    return <PartnerDetailedInfo>[];
                  }
                },

                itemBuilder: (context, partner) {
                  return ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        (partner.shopName?.isNotEmpty == true)
                            ? partner.shopName![0].toUpperCase()
                            : '?',
                      ),
                    ),
                    title: Text(
                      "${partner.name ?? 'N/A'}(${partner.shopName ?? 'N/A'})",
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        overflow: TextOverflow.ellipsis,
                      ),
                      maxLines: 1,
                    ),
                    subtitle: partner.mobile != null
                        ? Text(
                            !partner.mobile!.startsWith('+880')
                                ? "+880-${partner.mobile!}"
                                : partner.mobile!,
                            style: textTheme.bodySmall!.copyWith(
                              color: colorScheme.onSecondaryContainer,
                            ),
                          )
                        : null,
                  );
                },

                onSelected: (partner) {
                  setState(() {
                    _selectedPartner = partner;
                    _searchController.text = partner.shopName ?? '';
                  });
                  ref.read(srStockFilterProvider.notifier).update((state) {
                    return state.copyWith(distributorId: partner.id);
                  });
                },

                builder: (context, textController, focusNode) {
                  if (textController.text != _searchController.text) {
                    textController.value = _searchController.value;
                  }

                  return TextField(
                    controller: _searchController,
                    focusNode: focusNode,
                    decoration: InputDecoration(
                      hintText: 'Search Partner by Name',
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 12.0, right: 8.0),
                        child: Icon(Icons.search, color: colorScheme.primary),
                      ),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : GestureDetector(
                              onTap: () {
                                setState(() {
                                  _searchController.clear();
                                  _selectedPartner = null;
                                });
                                focusNode.unfocus();
                                ref.read(srStockFilterProvider.notifier).update(
                                  (state) {
                                    return state.copyWith(distributorId: null);
                                  },
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(right: 12.0),
                                child: Icon(
                                  Icons.clear,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surface,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: colorScheme.outlineVariant,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: colorScheme.primary,
                          width: 1.2,
                        ),
                      ),
                    ),
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSecondaryContainer,
                    ),
                    onChanged: (s) {
                      setState(() {});
                    },
                  );
                },

                // when nothing found
                emptyBuilder: (context) {
                  return Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      appText.noPartnersFound,
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                  );
                },
              ),
            ),
            ref
                .watch(catalogsProvider)
                .when(
                  loading: () =>
                      const Expanded(child: Center(child: ApiLoader())),
                  error: (err, st) => Expanded(
                    child: Row(
                      children: [
                        Text(
                          appText.failedToLoadData,
                          style: TextStyle(color: colorScheme.error),
                        ),
                        SizedBox(width: 5),
                        Reload(onTap: () => ref.refresh(catalogsProvider)),
                      ],
                    ),
                  ),
                  data: (items) {
                    List<TabItem> categories = items
                        .map(
                          (item) => TabItem(
                            mark: item.id.toString(),
                            label: item.name,
                          ),
                        )
                        .toList();
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Tabs(
                        tabs: categories,
                        initialIndex: 0,
                        onTabSelected: (cat) {
                          setState(() {
                            _selectedCategory = cat;
                            selectedCategoryId = _selectedCategory?.mark != null
                                ? int.tryParse(_selectedCategory!.mark)
                                : null;
                          });
                          final current = ref.read(srStockFilterProvider);
                          ref
                              .read(srStockFilterProvider.notifier)
                              .state = StockFilter(
                            limit: current.limit,
                            categoryId: selectedCategoryId,
                            status: current.status,
                            distributorId: _selectedPartner?.id,
                          );
                        },
                        labelColor: colorScheme.primary,
                        underlineTabColor: colorScheme.primary,
                        unselectedColor: colorScheme.tertiaryFixed,
                      ),
                    );
                  },
                ),

            SizedBox(height: 10),
            Expanded(
              child: _buildInfiniteProductItem(
                productStockState,
                productStockNotifier,
                colorScheme,
                textTheme,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfiniteProductItem(
    PaginatedListState<ProductStock> productState,
    dynamic productNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return InfiniteScrollList<ProductStock>(
      state: productState,
      onLoadMore: () {
        productNotifier.loadMore();
      },
      onRefresh: () {
        productNotifier.refresh();
      },
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      itemBuilder: (context, item, index) {
        return Padding(
          padding: const EdgeInsets.all(4.0),
          child: _buildProductItem(item, colorScheme, textTheme),
        );
      },
      emptyWidget: _buildEmptyWidget(colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildProductItem(
    ProductStock inventory,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          RoundedCachedImage(
            imageUrl: inventory.imageUrl ?? "",
            width: 50,
            height: 50,
          ),
          const SizedBox(width: 10),

          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inventory.productName ?? "-",
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    Flexible(
                      child: Text(
                        "Partner: ${inventory.partnerName ?? "-"}",
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      "(${inventory.userRole?.displayName ?? "-"})",
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),

                Text(
                  "Shop: ${inventory.partnerShopName ?? "-"}",
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 5,
                    horizontal: 8,
                  ),
                  decoration: BoxDecoration(
                    color: inventory.status?.color.withAlpha(
                      (.1 * 255).round(),
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    inventory.status!.displayValue,
                    style: textTheme.bodySmall!.copyWith(
                      color: inventory.status!.color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                appText.srDashboardStock,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.secondaryFixedDim,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "${inventory.qtyOnHand?.toStringAsFixed(0)} pcs",
                style: textTheme.headlineMedium!.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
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
            appText.noProductsFound,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.productsWillAppearOnceAdded,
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
