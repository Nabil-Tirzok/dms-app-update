import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/product_stock.dart';
import 'package:dms_app/models/stock_filter.dart';
import 'package:dms_app/providers/order_cart_provider.dart';
import 'package:dms_app/providers/stock_provider.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/reload.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:dms_app/widgets/top_menu_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DistributorInventory extends ConsumerStatefulWidget {
  final bool showBackButton;

  const DistributorInventory({super.key, this.showBackButton = true});

  @override
  ConsumerState<DistributorInventory> createState() =>
      _DistributorInventoryState();
}

class _DistributorInventoryState extends ConsumerState<DistributorInventory> {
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
      distributorWiseSrStockProvider,
    );
    final productStockNotifier = ref.read(
      distributorWiseSrStockProvider.notifier,
    );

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
                appText,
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
    AppLocalizations appText,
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
          child: _buildProductItem(item, colorScheme, textTheme, appText),
        );
      },
      emptyWidget: _buildEmptyWidget(appText, colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildProductItem(
    ProductStock inventory,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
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

                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 6,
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
                      fontSize: 10,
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
