import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/order_info.dart';
import 'package:dms_app/pages/order/confirm_order.dart';
import 'package:dms_app/providers/order_cart_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CartOverview extends ConsumerStatefulWidget {
  const CartOverview({super.key});

  @override
  ConsumerState<CartOverview> createState() => _CartOverviewState();
}

class _CartOverviewState extends ConsumerState<CartOverview> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    OrderInfo orderInfo = ref.watch(primarySaleCartProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.cartOverview,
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
      body: Padding(
        padding: EdgeInsetsGeometry.all(2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            orderInfo.products.isEmpty
                ? _buildEmptyCart(colorScheme, textTheme)
                : Expanded(
                    child: ListView.builder(
                      itemBuilder: (context, index) {
                        final product = orderInfo.products.values.elementAt(
                          index,
                        );
                        return ListTile(
                          title: Text(
                            product.name,
                            style: textTheme.bodyLarge!.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${product.orderAmount} x ৳${(product.retailerPrice ?? product.price).toStringAsFixed(2)}',
                            style: textTheme.bodySmall!.copyWith(
                              color: colorScheme.secondaryFixedDim,
                            ),
                          ),
                          leading: RoundedCachedImage(
                            imageUrl: product.imageUrl,
                            width: 50,
                            height: 50,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '৳${(product.orderAmount * (product.retailerPrice ?? product.price)).toStringAsFixed(2)}',
                                style: textTheme.bodyLarge!.copyWith(
                                  color: colorScheme.onSecondaryContainer,
                                ),
                              ),
                              SizedBox(width: 5),
                              GestureDetector(
                                onTap: () {
                                  ref
                                      .read(primarySaleCartProvider.notifier)
                                      .removeProduct(product.id);
                                  ref
                                      .read(primarySaleCartProvider.notifier)
                                      .cartOverviewCalc();
                                },
                                child: SvgPicture.asset(
                                  Constants.deleteIconSvg,
                                  width: 25,
                                  height: 25,
                                  colorFilter: ColorFilter.mode(
                                    colorScheme.tertiaryFixed,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      itemCount: orderInfo.products.length,
                      shrinkWrap: true,
                    ),
                  ),

            orderInfo.products.isEmpty
                ? Container()
                : _buildSummary(
                    subtotal: orderInfo.totalOrderAmount ?? 0.0,
                    vat: 5,
                    discount: orderInfo.totalDiscount ?? 0.0,
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary({
    required double subtotal,
    required double vat,
    required double discount,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).round()),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Subtotal
              _buildSummaryRow(
                label: appText.subtotal,
                value: '৳${subtotal.toStringAsFixed(2)}',
                textTheme: textTheme,
                colorScheme: colorScheme,
              ),
              const SizedBox(height: 8),

              // Discount
              _buildSummaryRow(
                label: appText.discount,
                value: '-৳${discount.toStringAsFixed(2)}',
                textTheme: textTheme,
                colorScheme: colorScheme,
              ),

              // // VAT
              // _buildSummaryRow(
              //   label: '${appText.vat} (5%)',
              //   value: '৳${vat.toStringAsFixed(2)}',
              //   textTheme: textTheme,
              //   colorScheme: colorScheme,
              // ),
              const Divider(height: 24),

              // Total
              _buildSummaryRow(
                label: appText.grandTotal,
                value: '৳${(subtotal - discount).toStringAsFixed(2)}',
                textTheme: textTheme,
                colorScheme: colorScheme,
                isTotal: true,
              ),

              const SizedBox(height: 16),

              // Checkout button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(FadeRoute(page: ConfirmOrder()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Text(
                    appText.reviewOrder,
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow({
    required String label,
    required String value,
    required TextTheme textTheme,
    required ColorScheme colorScheme,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: textTheme.bodyMedium!.copyWith(
            color: isTotal
                ? colorScheme.primary
                : colorScheme.secondaryFixedDim,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            fontSize: isTotal ? 16 : null,
          ),
        ),
        Text(
          value,
          style: textTheme.bodyMedium!.copyWith(
            color: isTotal
                ? colorScheme.primary
                : colorScheme.onSecondaryContainer,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            fontSize: isTotal ? 16 : null,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCart(ColorScheme colorScheme, TextTheme textTheme) {
    AppLocalizations appText = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 50),
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: colorScheme.onSecondaryContainer.withAlpha(
              (.3 * 255).round(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            appText.yourCartIsEmpty,
            style: textTheme.headlineSmall!.copyWith(
              color: colorScheme.onSecondaryContainer.withAlpha(
                (.5 * 255).round(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            appText.addProductsToGetStarted,
            style: textTheme.bodyMedium!.copyWith(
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
