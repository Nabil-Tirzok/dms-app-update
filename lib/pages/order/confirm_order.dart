import 'package:dms_app/database/local_order_database.dart';
import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/order_create_response.dart';
import 'package:dms_app/models/order_info.dart';
import 'package:dms_app/models/server_info.dart';
import 'package:dms_app/pages/order/order_success.dart';
import 'package:dms_app/pages/order/sync_center.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/offline_order_provider.dart';
import 'package:dms_app/providers/order_cart_provider.dart';
import 'package:dms_app/providers/server_notifier.dart';
import 'package:dms_app/repositories/product_repo.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/custom_radio_button.dart';
import 'package:dms_app/widgets/date_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConfirmOrder extends ConsumerStatefulWidget {
  const ConfirmOrder({super.key});

  @override
  ConsumerState<ConfirmOrder> createState() => _ConfirmOrderState();
}

class _ConfirmOrderState extends ConsumerState<ConfirmOrder> {
  final ScrollController _scrollController = ScrollController();
  String? selectedPaymentOption;
  DateTime? selectedDeliveryDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    String? shopName;
    String? address;
    String? areaName;
    String? districtName;
    String? phone;

    OrderInfo orderInfo = ref.watch(primarySaleCartProvider);
    if (orderInfo.saleType == SaleType.primary) {
      shopName = orderInfo.shopName;
      address = orderInfo.address;
      areaName = orderInfo.areaName;
      districtName = orderInfo.districtName;
      phone = orderInfo.phone;
    } else {
      shopName = orderInfo.sellerShopName;
      address = orderInfo.sellerAddress;
      areaName = orderInfo.sellerAreaName;
      districtName = orderInfo.sellerDistrictName;
      phone = orderInfo.sellerPhone;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.confirmOrder,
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
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 15),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPartnerDetails(
                  orderInfo.saleType == SaleType.primary
                      ? appText.partnerDetails
                      : appText.dealerDetails,
                  shopName,
                  address,
                  areaName,
                  districtName,
                  phone,
                  themeData,
                  textTheme,
                  colorScheme,
                ),
                orderInfo.saleType == SaleType.secondary
                    ? _buildPartnerDetails(
                        appText.retailerDetails,
                        orderInfo.shopName,
                        orderInfo.address,
                        orderInfo.areaName,
                        orderInfo.districtName,
                        orderInfo.phone,
                        themeData,
                        textTheme,
                        colorScheme,
                      )
                    : SizedBox(),
                SizedBox(height: 15),
                Text(
                  appText.orderItemsCapital,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 7),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 200),
                  child: RawScrollbar(
                    controller: _scrollController,
                    thumbVisibility: true,
                    trackVisibility: true,
                    thickness: 6,
                    thumbColor: colorScheme.secondary,
                    radius: Radius.circular(6),
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: themeData.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ...orderInfo.products.values.map((product) {
                              return Column(
                                children: [
                                  ListTile(
                                    visualDensity: const VisualDensity(
                                      vertical: -4,
                                    ),
                                    contentPadding: EdgeInsets.zero,
                                    title: Row(
                                      children: [
                                        Flexible(
                                          fit: FlexFit.loose,
                                          child: Text(
                                            product.name,
                                            style: textTheme.bodyMedium!
                                                .copyWith(
                                                  color: colorScheme.primary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          ' (x${product.orderAmount.toInt()})',
                                          style: textTheme.bodySmall!.copyWith(
                                            color: colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: Text(
                                      '৳${(product.orderAmount * (product.retailerPrice ?? product.price)).toStringAsFixed(2)}',
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: colorScheme.onSecondaryContainer,
                                      ),
                                    ),
                                  ),
                                  if (product != orderInfo.products.values.last)
                                    Divider(
                                      thickness: 1,
                                      color: colorScheme.secondaryFixedDim
                                          .withAlpha((.3 * 255).round()),
                                    ),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  appText.totals,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 7),
                Container(
                  decoration: BoxDecoration(
                    color: themeData.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: EdgeInsets.all(10),
                  child: Column(
                    children: [
                      _buildTotalRow(
                        appText.subtotal,
                        '৳${orderInfo.totalOrderAmount?.toStringAsFixed(2)}',
                        textTheme,
                        colorScheme,
                      ),
                      _buildTotalRow(
                        appText.discount,
                        '- ৳${orderInfo.totalDiscount?.toStringAsFixed(2)}',
                        textTheme,
                        colorScheme,
                      ),
                      Divider(
                        height: 20,
                        color: colorScheme.secondaryFixedDim.withAlpha(
                          (.2 * 255).round(),
                        ),
                      ),
                      _buildTotalRow(
                        appText.grandTotal,
                        '৳${((orderInfo.totalOrderAmount ?? 0) - (orderInfo.totalDiscount ?? 0)).toStringAsFixed(2)}',
                        textTheme,
                        colorScheme,
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  appText.paymentType,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 7),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildPaymentTypeSection(
                        label: "Cash",
                        colorScheme: colorScheme,
                        themeData: themeData,
                        value: "cash",
                      ),
                      SizedBox(width: 8),
                      _buildPaymentTypeSection(
                        label: "Credit",
                        colorScheme: colorScheme,
                        themeData: themeData,
                        value: "credit",
                      ),
                      SizedBox(width: 8),
                      _buildPaymentTypeSection(
                        label: "Partial",
                        colorScheme: colorScheme,
                        themeData: themeData,
                        value: "partial",
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  appText.deliveryDetailsCapital,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(15),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: themeData.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DatePicker(
                        title: Text(
                          appText.selectDeliveryDate,
                          style: Theme.of(context).textTheme.bodySmall!
                              .copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        onDateSelected: (value) => selectedDeliveryDate = value,
                      ),
                      SizedBox(height: 8),
                      Text(
                        appText.deliveryAddress,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "${orderInfo.address?.isNotEmpty == true ? orderInfo.address : '-'}, "
                        "${orderInfo.areaName?.isNotEmpty == true ? orderInfo.areaName : '-'}, "
                        "${orderInfo.districtName?.isNotEmpty == true ? orderInfo.districtName : '-'}",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall!.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 40),
                Divider(
                  height: 1.5,
                  color: colorScheme.secondaryFixedDim.withAlpha(
                    (.3 * 255).round(),
                  ),
                ),
                SizedBox(height: 10),
                AppButton(
                  label: appText.placeOrder,
                  loading: _isLoading,
                  loaderColor: colorScheme.tertiaryFixed,
                  onPressed: () async {
                    var shouldClearCart = false;
                    try {
                      setState(() {
                        _isLoading = true;
                      });
                      final orderToSubmit = orderInfo.copyWith(
                        paymentType: selectedPaymentOption,
                        deliveryDate: selectedDeliveryDate,
                      );
                      ref
                          .read(primarySaleCartProvider.notifier)
                          .setOrderDetails(
                            paymentType: selectedPaymentOption,
                            deliveryDate: selectedDeliveryDate,
                          );
                      if (orderToSubmit.partnerId == null ||
                          orderToSubmit.saleType == null ||
                          !orderToSubmit.products.values.any(
                            (product) => product.orderAmount > 0,
                          ) ||
                          (orderToSubmit.saleType == SaleType.secondary &&
                              orderToSubmit.sellerPartnerId == null)) {
                        CustomSnackBar.showError(
                          context,
                          'Select a valid partner and at least one product before placing the order.',
                        );
                        return;
                      }
                      final authInfo = ref.read(authProvider);
                      final serverInfo = ref.read(serverProvider);
                      final serverKey = LocalOrderDatabase.scopeFor(
                        serverUrl: serverInfo.baseUrl,
                        login: authInfo.login,
                      );

                      if (serverInfo.status != ServerStatus.connected) {
                        await ref
                            .read(offlineOrderRepositoryProvider)
                            .saveDraft(
                              serverKey: serverKey,
                              order: orderToSubmit,
                            );
                        shouldClearCart = true;
                        if (!context.mounted) return;
                        CustomSnackBar.showSuccess(
                          context,
                          'Order saved as an offline draft.',
                        );
                        Navigator.of(context).pushAndRemoveUntil(
                          FadeRoute(page: const SyncCenter()),
                          (route) => route.isFirst,
                        );
                        return;
                      }

                      final cartRepo = ProductRepo();
                      ApiResult<OrderCreateResponse> orderCreateResponse =
                          await cartRepo.createOrder(
                            token: authInfo.token,
                            orderInfo: orderToSubmit,
                          );
                      if (!context.mounted) return;
                      if (orderCreateResponse.isSuccess) {
                        OrderCreateResponse? orderResponse =
                            orderCreateResponse.data;
                        shouldClearCart = true;
                        CustomSnackBar.showSuccess(
                          context,
                          "Order placed successfully. Order ID: ${orderResponse?.orderId}",
                        );
                        Navigator.of(context).pushAndRemoveUntil(
                          FadeRoute(
                            page: OrderSuccess(
                              role: orderToSubmit.partnerRole!,
                              partner: orderToSubmit.shopName ?? '',
                              totalAmount: orderResponse?.totalAmount ?? 0.0,
                              itemCount: orderToSubmit.products.values.fold(
                                0,
                                (sum, item) => sum + item.orderAmount.toInt(),
                              ),
                              saleType: orderToSubmit.saleType!,
                            ),
                          ),
                          (route) => route.isFirst,
                        );
                      } else if (ref.read(serverProvider).status ==
                              ServerStatus.disconnected &&
                          orderCreateResponse.statusCode == null) {
                        await ref
                            .read(offlineOrderRepositoryProvider)
                            .saveDraft(
                              serverKey: serverKey,
                              order: orderToSubmit,
                              status: 'needs_review',
                            );
                        shouldClearCart = true;
                        if (!context.mounted) return;
                        CustomSnackBar.showSuccess(
                          context,
                          'Connection was lost. Draft saved; verify it before syncing.',
                        );
                        Navigator.of(context).pushAndRemoveUntil(
                          FadeRoute(page: const SyncCenter()),
                          (route) => route.isFirst,
                        );
                      } else {
                        CustomSnackBar.showError(
                          context,
                          orderCreateResponse.errorMessage ??
                              "Failed to place order. Please try again.",
                        );
                      }
                    } catch (error) {
                      if (context.mounted) {
                        CustomSnackBar.showError(
                          context,
                          'Could not save or place the order: $error',
                        );
                      }
                    } finally {
                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                        });
                        if (shouldClearCart) {
                          ref.read(primarySaleCartProvider.notifier).clear();
                        }
                      }
                    }
                  },
                  bgColor: colorScheme.tertiaryFixed,
                  borderRadius: BorderRadius.circular(25),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    String value,
    TextTheme textTheme,
    ColorScheme colorScheme, {
    bool isTotal = false,
  }) {
    TextStyle textStyle = isTotal
        ? textTheme.bodyLarge!
        : textTheme.bodyMedium!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textStyle.copyWith(
              color: isTotal
                  ? colorScheme.primary
                  : colorScheme.onSecondaryContainer,
              fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: textStyle.copyWith(
              color: isTotal
                  ? colorScheme.primary
                  : colorScheme.onSecondaryContainer,
              fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTypeSection({
    required String label,
    required ColorScheme colorScheme,
    required ThemeData themeData,
    required String value,
  }) {
    return SizedBox(
      width: 102,
      child: CustomRadioButton(
        value: value,
        groupValue: selectedPaymentOption,
        label: label,
        onChanged: (String? value) {
          setState(() {
            if (value != null && value == selectedPaymentOption) {
              selectedPaymentOption = null;
              return;
            }
            selectedPaymentOption = value;
          });
        },
        selectedBackgroundColor: themeData.scaffoldBackgroundColor,
        unselectedBackgroundColor: themeData.scaffoldBackgroundColor,
        selectedColor: colorScheme.secondary,
        unselectedColor: colorScheme.secondaryFixedDim,
        selectedTextColor: colorScheme.primary,
        unselectedTextColor: colorScheme.onSecondaryContainer,
        borderRadius: BorderRadius.circular(25),
      ),
    );
  }

  Widget _buildPartnerDetails(
    String label,
    String? shopName,
    String? address,
    String? areaName,
    String? districtName,
    String? phone,
    ThemeData themeData,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodyMedium!.copyWith(
            color: colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 7),
        Container(
          decoration: BoxDecoration(
            color: themeData.scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primaryContainer.withAlpha(
                        (.2 * 255).round(),
                      ),
                    ),
                    child: Icon(
                      Icons.storefront_sharp,
                      color: colorScheme.primary,
                    ),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shopName ?? '',
                          style: textTheme.bodyLarge!.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${address ?? '-'}, '
                          '${areaName ?? '-'}, '
                          '${districtName ?? '-'}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Divider(
                height: 15,
                color: colorScheme.secondaryFixedDim.withAlpha(
                  (.2 * 255).round(),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.primaryContainer.withAlpha(
                        (.2 * 255).round(),
                      ),
                    ),
                    child: Icon(Icons.phone, color: colorScheme.primary),
                  ),
                  SizedBox(width: 15),
                  Text(
                    '+880 $phone',
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
