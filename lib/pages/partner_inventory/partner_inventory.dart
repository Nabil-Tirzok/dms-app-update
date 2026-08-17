import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/product_stock.dart';
import 'package:dms_app/models/stock_filter.dart';
import 'package:dms_app/providers/dealer_dashboard_provider.dart';
import 'package:dms_app/providers/order_cart_provider.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/reload.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:dms_app/widgets/top_menu_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PartnerInventory extends ConsumerStatefulWidget {
  const PartnerInventory({super.key});

  @override
  ConsumerState<PartnerInventory> createState() => _PartnerInventoryState();
}

class _PartnerInventoryState extends ConsumerState<PartnerInventory> {
  TabItem? _selectedCategory;
  int? selectedCategoryId;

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
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    PaginatedListState<ProductStock> productStockState = ref.watch(
      dealerStockProvider,
    );
    final productStockNotifier = ref.read(dealerStockProvider.notifier);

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
            ref.read(dealerStockFilterProvider.notifier).state =
                const StockFilter.initial();
          }
        },
        child: Column(
          children: [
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
                          final current = ref.read(dealerStockFilterProvider);
                          ref
                              .read(dealerStockFilterProvider.notifier)
                              .state = StockFilter(
                            limit: current.limit,
                            categoryId: selectedCategoryId,
                            status: current.status,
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
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                Row(
                  children: [
                    Text(
                      "${appText.srDashboardStock}: ${inventory.qtyOnHand?.toStringAsFixed(0)} pcs",
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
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
              ],
            ),
          ),

          const SizedBox(width: 10),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.add_shopping_cart,
              color: Colors.white,
              size: 20,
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
