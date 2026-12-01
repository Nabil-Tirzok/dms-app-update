import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/order_info.dart';
import 'package:dms_app/models/product_info.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/pages/order/cart_overview.dart';
import 'package:dms_app/providers/order_cart_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/api_loader.dart';
import 'package:dms_app/widgets/inifinite_scroll.dart';
import 'package:dms_app/widgets/paginated_list_state.dart';
import 'package:dms_app/widgets/plus_minus_stepper.dart';
import 'package:dms_app/widgets/reload.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:dms_app/widgets/top_menu_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductCatalog extends ConsumerStatefulWidget {
  final bool isSecendary;
  const ProductCatalog({super.key, this.isSecendary = false});

  @override
  ConsumerState<ProductCatalog> createState() => _ProductCatalogState();
}

class _ProductCatalogState extends ConsumerState<ProductCatalog> {
  TabItem? _selectedCategory;
  int? selectedCategoryId;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.invalidate(catalogsProvider));
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    OrderInfo orderInfo = ref.watch(primarySaleCartProvider);
    final serverInfo = ref.watch(serverProvider);
    int? partnerId;
    if (widget.isSecendary) {
      partnerId = ref.read(primarySaleCartProvider).sellerPartnerId;
    }

    PaginatedListState<ProductInfo> productState = ref.watch(
      productsProvider((categoryId: selectedCategoryId, partnerId: partnerId)),
    );
    final productNotifier = ref.read(
      productsProvider((
        categoryId: selectedCategoryId,
        partnerId: partnerId,
      )).notifier,
    );
    final orderCartNotifier = ref.read(primarySaleCartProvider.notifier);

    return Scaffold(
      backgroundColor: themeData.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          appText.productCatalog,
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
      bottomNavigationBar: SafeArea(
        top: false,
        left: false,
        right: false,
        bottom: true,
        child: Container(
          width: double.infinity,
          height: 80,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((0.05 * 255).round()),
                blurRadius: 10,
                spreadRadius: 1,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 15.0,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: colorScheme.primary.withAlpha((.2 * 255).round()),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${orderInfo.products.length} items",
                        style: textTheme.bodyMedium!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "${appText.total}: ৳ ${IntlUtils.formatIndian(orderInfo.totalOrderAmount)}",
                        style: textTheme.bodyLarge!.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {
                      orderCartNotifier.cartOverviewCalc();
                      Navigator.of(
                        context,
                      ).push(FadeRoute(page: CartOverview()));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(appText.viewCart),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            if (widget.isSecendary) {
              orderCartNotifier.clearSecondaryCart();
              orderCartNotifier.clearPartner();
            } else {
              orderCartNotifier.clear();
            }
          }
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    fit: FlexFit.loose,
                    child: Text(
                      '${appText.partner}: ${orderInfo.shopName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    ' | ',
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Flexible(
                    fit: FlexFit.loose,
                    child: Text(
                      '${appText.area}: ${orderInfo.areaName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              if (serverInfo.status != ServerStatus.connected)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Offline: showing saved products. Prices and stock may be outdated.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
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
                            appText.srDashboardDataLoadFailed,
                            style: TextStyle(color: colorScheme.error),
                          ),
                          SizedBox(width: 5),
                          Reload(onTap: () => ref.refresh(catalogsProvider)),
                        ],
                      ),
                    ),
                    data: (items) {
                      if (items.isNotEmpty && selectedCategoryId == null) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted && selectedCategoryId == null) {
                            setState(() {
                              selectedCategoryId = items.first.id;
                            });
                          }
                        });
                      }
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
                              selectedCategoryId =
                                  _selectedCategory?.mark != null
                                  ? int.tryParse(_selectedCategory!.mark)
                                  : null;
                            });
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
                  productState,
                  productNotifier,
                  orderInfo,
                  orderCartNotifier,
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

  Widget _buildInfiniteProductItem(
    dynamic productState,
    dynamic productNotifier,
    OrderInfo orderInfo,
    dynamic orderCartNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return InfiniteScrollList<ProductInfo>(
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
          child: _buildProductItem(
            item,
            orderInfo,
            orderCartNotifier,
            colorScheme,
            textTheme,
          ),
        );
      },
      emptyWidget: _buildEmptyWidget(colorScheme, textTheme),
      loadingWidget: Center(child: ApiLoader(width: 400, height: 400)),
    );
  }

  Widget _buildProductItem(
    ProductInfo productInfo,
    OrderInfo orderInfo,
    dynamic orderCartNotifier,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final appText = AppLocalizations.of(context)!;

    // Get the most up-to-date product from the cart, or fallback to the original
    final cartItem = orderInfo.products[productInfo.id];
    final displayProduct = cartItem ?? productInfo;

    final stock = displayProduct.stock;
    final hasCustomPrice = displayProduct.retailerPrice != null;
    final currentPrice = displayProduct.retailerPrice ?? displayProduct.price;

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.05 * 255).round()),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // IMAGE SECTION
            SizedBox(
              width: 80,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  RoundedCachedImage(
                    imageUrl: productInfo.imageUrl,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      bottomLeft: Radius.circular(15),
                    ),
                  ),
                  if (displayProduct.discount > 0)
                    Positioned(
                      top: 6,
                      left: -10,
                      child: Transform.rotate(
                        angle: -0.75,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFCF1D2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '${productInfo.discount.toInt()} % OFF',
                            style: const TextStyle(
                              color: Color(0xFF9F7700),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // DETAILS SECTION
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8, top: 4, bottom: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      productInfo.name,
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    Text(
                      "${appText.packSize}: ${productInfo.uom ?? "N/A"}",
                      style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    // PRICE AND EDIT CONTROLS
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (hasCustomPrice)
                              Text(
                                "৳ ${displayProduct.price.toStringAsFixed(2)}",
                                style: textTheme.bodySmall!.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                  color: colorScheme.secondaryFixedDim
                                      .withAlpha((0.6 * 255).round()),
                                  fontSize: 10,
                                  height: 1,
                                ),
                              ),
                            Text(
                              "${appText.price}: ৳ ${currentPrice.toStringAsFixed(2)}",
                              style: textTheme.bodyMedium!.copyWith(
                                color: hasCustomPrice
                                    ? Colors.orange.shade700
                                    : colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        if (widget.isSecendary) ...[
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => _showPriceEditModal(
                              displayProduct,
                              orderCartNotifier,
                            ),
                            child: Icon(
                              Icons.edit_square,
                              size: 20,
                              color: colorScheme.primary,
                            ),
                          ),
                          if (hasCustomPrice) ...[
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                final revertedProduct = displayProduct
                                    .resetRetailerPrice();
                                orderCartNotifier.updateProduct(
                                  displayProduct.id,
                                  revertedProduct,
                                );
                              },
                              child: Icon(
                                Icons.refresh_rounded,
                                size: 20,
                                color: colorScheme.error,
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),

                    // STOCK AND STEPPER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            stock == null
                                ? "${appText.srDashboardStock}: N/A"
                                : "${appText.srDashboardStock}: ${stock.toInt()} pcs",
                            style: textTheme.bodySmall!.copyWith(
                              color: (stock == null || stock < 1)
                                  ? colorScheme.error
                                  : colorScheme.secondaryFixedDim,
                              fontWeight: (stock == null || stock < 1)
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        PlusMinusStepper(
                          // Read amount from displayProduct directly
                          value: displayProduct.orderAmount,
                          onChanged: (v) {
                            // FIX: Use displayProduct to preserve custom prices!
                            final updatedProduct = displayProduct.copyWith(
                              orderAmount: v,
                            );
                            orderCartNotifier.updateProduct(
                              productInfo.id,
                              updatedProduct,
                            );
                          },
                          min: 0,
                          max: widget.isSecendary && stock != null
                              ? stock.toInt()
                              : null,
                          width: 110,
                          height: 32,
                          borderRadius: 15,
                          backgroundColor: colorScheme.tertiaryFixedDim,
                          buttonColor: colorScheme.primary,
                          buttonDisabledColor: colorScheme.primary,
                          textColor: colorScheme.primary,
                          textSize: 14,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget(ColorScheme colorScheme, TextTheme textTheme) {
    final appText = AppLocalizations.of(context)!;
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

  void _showPriceEditModal(ProductInfo product, dynamic orderCartNotifier) {
    final TextEditingController priceController = TextEditingController(
      text: (product.retailerPrice ?? product.price).toStringAsFixed(2),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        final appText = AppLocalizations.of(context)!;

        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appText.setCustomPrice,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                product.name,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.secondaryFixedDim,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  labelText: "${appText.price} (৳)",
                  prefixIcon: Icon(
                    Icons.currency_exchange,
                    color: colorScheme.primary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final newPrice = double.tryParse(priceController.text);
                    if (newPrice != null) {
                      final updatedProduct = product.copyWith(
                        retailerPrice: newPrice,
                      );
                      orderCartNotifier.updateProduct(
                        product.id,
                        updatedProduct,
                      );
                    }
                    Navigator.pop(context);
                  },
                  child: Text(
                    appText.savePrice,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
