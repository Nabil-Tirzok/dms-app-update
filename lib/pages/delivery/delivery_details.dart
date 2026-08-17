import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/delivery_line.dart';
import 'package:dms_app/pages/delivery/proof_of_delivery.dart';
import 'package:dms_app/providers/delivery_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/app_text_field.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeliveryDetails extends ConsumerStatefulWidget {
  const DeliveryDetails({super.key});

  @override
  ConsumerState<DeliveryDetails> createState() => _DeliveryDetailsState();
}

class _DeliveryDetailsState extends ConsumerState<DeliveryDetails> {
  final TextEditingController _notesController = TextEditingController();
  final Map<int, TextEditingController> _qtyControllers = {};

  @override
  void dispose() {
    for (final c in _qtyControllers.values) {
      c.dispose();
    }
    _notesController.dispose();
    super.dispose();
  }

  TextEditingController _getController(int key, String initValue) {
    return _qtyControllers.putIfAbsent(
      key,
      () => TextEditingController(text: initValue),
    );
  }

  void _setDeliveryState() {
    DeliveryStateNotifier deliveryStateNotifier = ref.read(
      deliveryStateProvider.notifier,
    );

    deliveryStateNotifier.setNotes(_notesController.text);
    for (final c in _qtyControllers.entries) {
      final qty = double.tryParse(c.value.text);
      if (qty != null) {
        deliveryStateNotifier.updateDeliveredQuantity(c.key, qty);
      }
    }
  }

  String _firstNonEmpty(String? a, String? b, String fallback) {
    if (a?.isNotEmpty ?? false) return a!;
    if (b?.isNotEmpty ?? false) return b!;
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final deliveryState = ref.read(deliveryStateProvider);

    final address = deliveryState.partner?.address;

    final String from = _firstNonEmpty(
      deliveryState.sellerShopName,
      deliveryState.sellerName,
      Constants.companyName,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          appText.deliveryDetails,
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
      body: PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            ref.read(deliveryStateProvider.notifier).reset();
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha((0.08 * 255).round()),
                        blurRadius: 12,
                        spreadRadius: 1,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 15,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withAlpha(
                                (.12 * 255).round(),
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.store,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  deliveryState.partner?.shopName ?? "",
                                  style: textTheme.bodyMedium!.copyWith(
                                    color: colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  (address != null && address.isNotEmpty)
                                      ? address
                                      : 'N/A',
                                  style: textTheme.bodySmall!.copyWith(
                                    color: colorScheme.onSecondaryContainer
                                        .withAlpha((.7 * 255).round()),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colorScheme.secondaryFixedDim.withAlpha(
                                  (.4 * 255).round(),
                                ),
                              ),
                            ),
                            child: Icon(
                              Icons.phone,
                              color: colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            '${appText.from}:',
                            style: textTheme.bodyMedium!.copyWith(
                              color: colorScheme.onSecondaryContainer.withAlpha(
                                (.7 * 255).round(),
                              ),
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            from,
                            style: textTheme.bodyMedium!.copyWith(
                              color: colorScheme.onSecondaryContainer.withAlpha(
                                (.7 * 255).round(),
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  appText.orderItems,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                _buildListForDeliverItems(
                  deliveryState.deliveryLines,
                  colorScheme,
                  textTheme,
                ),

                const SizedBox(height: 20),

                Text(
                  appText.notes,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),
                TextFormField(
                  minLines: 3,
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                  style: TextStyle(color: colorScheme.tertiaryFixed),
                  controller: _notesController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: colorScheme.surface,
                    hintText: "Add any additional notes here ...",
                    hintStyle: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: colorScheme.tertiaryFixed.withAlpha(80),
                        width: 1.2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: colorScheme.tertiaryFixed,
                        width: 2,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: appText.proceedToPOD,
                  onPressed: () {
                    bool hasNewDelivery = false;

                    for (final entry in _qtyControllers.entries) {
                      final moveId = entry.key;
                      final entered = double.tryParse(entry.value.text) ?? 0;

                      final line = deliveryState.deliveryLines.firstWhere(
                        (l) => l.moveId == moveId,
                      );

                      final initial = line.initQuantity ?? 0;

                      if (entered > initial) {
                        hasNewDelivery = true;
                        break;
                      }
                    }

                    if (!hasNewDelivery) {
                      CustomSnackBar.showError(
                        context,
                        "Please deliver at least one item.",
                      );
                      return;
                    }

                    _setDeliveryState();

                    Navigator.push(
                      context,
                      FadeRoute(page: const ProofOfDelivery()),
                    );
                  },
                  bgColor: colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListForDeliverItems(
    List<DeliveryLine> items,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildDeliveryItemCard(item, colorScheme, textTheme);
      },
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemCount: items.length,
    );
  }

  Widget _buildDeliveryItemCard(
    DeliveryLine item,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final appText = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.08 * 255).round()),
            blurRadius: 12,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          RoundedCachedImage(imageUrl: item.image ?? "", width: 70, height: 70),

          const SizedBox(width: 15),

          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                Text(
                  item.productDisplayName ?? 'N/A',
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 8),

                // Ordered Quantity
                Text(
                  '${appText.orderedQty}: ${item.productUomQty?.toStringAsFixed(0) ?? '0.00'}',
                  style: textTheme.bodySmall!.copyWith(
                    color: colorScheme.secondaryFixedDim,
                  ),
                ),

                const SizedBox(height: 8),

                // Delivered Quantity Input
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "${appText.deliveredQty}:",
                      style: textTheme.bodySmall!.copyWith(
                        color: colorScheme.secondaryFixedDim,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 90,
                      height: 38,
                      child: AppTextField(
                        hint: '',
                        controller: _getController(
                          item.moveId!,
                          item.quantityDone?.toStringAsFixed(0) ?? '0',
                        ),
                        width: double.infinity,
                        textColor: colorScheme.onSecondaryContainer,
                        textFontSize: 14,
                        borderRadius: 8,
                        enabledBorderColor: colorScheme.secondaryFixedDim
                            .withAlpha((.6 * 255).round()),
                        borderWidth: 1.2,
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          final enteredQty = double.tryParse(value) ?? 0;
                          final orderedQty = item.productUomQty ?? 0;

                          final safeQty = enteredQty > orderedQty
                              ? orderedQty
                              : enteredQty;

                          ref
                              .read(deliveryStateProvider.notifier)
                              .updateDeliveredQuantity(item.moveId!, safeQty);

                          if (enteredQty > orderedQty) {
                            final controller = _qtyControllers[item.moveId];
                            controller?.text = orderedQty.toStringAsFixed(0);
                            controller?.selection = TextSelection.fromPosition(
                              TextPosition(offset: controller.text.length),
                            );

                            CustomSnackBar.showError(
                              context,
                              "Delivered quantity cannot exceed ordered quantity",
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
