import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/delivery_line.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/models/return_state_info.dart';
import 'package:dms_app/providers/auth_provider.dart';
import 'package:dms_app/providers/delivery_provider.dart';
import 'package:dms_app/providers/return_provider.dart';
import 'package:dms_app/repositories/return_repo.dart';
import 'package:dms_app/utils/api_response_handler.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:dms_app/widgets/app_snackbar.dart';
import 'package:dms_app/widgets/plus_minus_stepper.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CreateReturn extends ConsumerStatefulWidget {
  final Picking? picking;
  const CreateReturn({super.key, this.picking});

  @override
  ConsumerState<CreateReturn> createState() => _CreateReturnState();
}

class _CreateReturnState extends ConsumerState<CreateReturn> {
  final ScrollController _scrollController = ScrollController();
  final FocusNode _notesFocusNode = FocusNode();
  final TextEditingController _notesController = TextEditingController();
  final Map<int, int> _returnAmount = {};
  bool _isLoading = false;

  @override
  void dispose() {
    _notesFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;

    final picking = widget.picking;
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SafeArea(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      bottom: 15,
                      left: 15.0,
                      right: 15,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTop(picking, textTheme, appText, colorScheme),
                        const Divider(),
                        _buildPartnerInfo(
                          picking,
                          colorScheme,
                          textTheme,
                          appText,
                        ),
                        const Divider(),
                        SizedBox(height: 5),
                        _buildDeliveryInfo(
                          picking,
                          colorScheme,
                          textTheme,
                          appText,
                        ),
                        SizedBox(height: 5),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.notes,
                              color: colorScheme.primaryContainer,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              appText.notes,
                              style: textTheme.bodyMedium!.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 5),
                        TextFormField(
                          minLines: 2,
                          maxLines: 3,
                          keyboardType: TextInputType.multiline,
                          style: TextStyle(color: colorScheme.tertiaryFixed),
                          controller: _notesController,
                          focusNode: _notesFocusNode,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colorScheme.surface,
                            hintText:
                                "Describe the issue or add specific instructions...",
                            hintStyle: textTheme.bodyMedium!.copyWith(
                              color: colorScheme.secondaryFixedDim,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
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

                        Spacer(),

                        AppButton(
                          label: appText.submitReturn,
                          onPressed: () async {
                            setState(() {
                              _isLoading = true;
                            });

                            try {
                              // Build the return lines, ignoring zeros
                              List<ReturnLine> returnLines = _returnAmount
                                  .entries
                                  .where((entry) => entry.value > 0)
                                  .map(
                                    (entry) => ReturnLine(
                                      moveId: entry.key,
                                      quantity: entry.value.toDouble(),
                                    ),
                                  )
                                  .toList();

                              // Call your API
                              ApiResult result = await ReturnRepo()
                                  .createReturn(
                                    ReturnCreateInfo(
                                      picking: picking,
                                      reason: _notesController.text,
                                      returnLines: returnLines,
                                    ),
                                    ref.read(authProvider).token,
                                  );

                              if (result.isSuccess) {
                                CustomSnackBar.showSuccess(
                                  context,
                                  "Return submitted successfully",
                                );
                              } else {
                                CustomSnackBar.showError(
                                  context,
                                  result.errorMessage ??
                                      "Failed to sumbit return",
                                );
                              }
                              ref.invalidate(returnSummaryProvider);
                              ref.invalidate(deliveryListProvider);
                              Navigator.of(context).pop();
                            } catch (e, stackTrace) {
                              debugPrint(
                                "Error submitting return: $e\n$stackTrace",
                              );
                              CustomSnackBar.showError(
                                context,
                                "Failed to sumbit return",
                              );
                            } finally {
                              if (mounted) {
                                setState(() {
                                  _isLoading = false;
                                });
                              }
                            }
                          },
                          loading: _isLoading,
                          bgColor: const Color(0xFF5417CF),
                          textColor: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                        ),

                        SizedBox(height: 15),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeliveryInfo(
    Picking? picking,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    int itemCount = picking?.deliveryLines?.length ?? 0;
    String itemString = itemCount == 1 ? "Item" : "Items";
    final lines = picking?.deliveryLines ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.inventory, color: colorScheme.primaryContainer),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                appText.deliveredItems,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: colorScheme.secondaryFixedDim.withAlpha(
                  (.2 * 255).round(),
                ),
              ),
              child: Text(
                "$itemCount $itemString",
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.secondaryFixedDim,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),

        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: 190),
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
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withAlpha(
                        (0.08 * 255).round(),
                      ),
                      blurRadius: 6,
                      spreadRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: _buildDeliveryItems(
                  lines,
                  textTheme,
                  appText,
                  colorScheme,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryItems(
    List<DeliveryLine> lines,
    TextTheme textTheme,
    AppLocalizations appText,
    ColorScheme colorScheme,
  ) {
    return Column(
      children: [
        ...lines.map(
          (line) => Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  RoundedCachedImage(
                    imageUrl: line.image ?? "",
                    borderRadius: const BorderRadius.all(Radius.circular(50)),
                    height: 60,
                    width: 60,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.productName ?? "N/A",
                          style: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: colorScheme.secondaryFixedDim
                                        .withAlpha((.1 * 255).round()),
                                  ),
                                  child: Text(
                                    "${appText.deliveredCapital}: ${line.quantityDone?.toStringAsFixed(0) ?? 0}",
                                    style: textTheme.bodySmall!.copyWith(
                                      color: colorScheme.onSecondaryContainer,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: colorScheme.secondaryFixedDim
                                        .withAlpha((.1 * 255).round()),
                                  ),
                                  child: Text(
                                    "${appText.returnableCapital}: ${line.remainingQty?.toStringAsFixed(0) ?? 0}",
                                    style: textTheme.bodySmall!.copyWith(
                                      color: colorScheme.onSecondaryContainer,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            PlusMinusStepper(
                              value: _returnAmount[line.moveId!] ?? 0,
                              onChanged: (v) {
                                setState(() {
                                  _returnAmount[line.moveId!] = v;
                                });
                              },
                              min: 0,
                              max: (line.remainingQty ?? 0).toInt(),
                              width: 90,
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
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPartnerInfo(
    Picking? picking,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.storefront_rounded, color: colorScheme.primaryContainer),
            const SizedBox(width: 5),
            Text(
              appText.partnerInformation,
              style: textTheme.bodyMedium!.copyWith(
                color: colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: colorScheme.secondaryFixedDim.withAlpha((.1 * 255).round()),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.surface,
                    ),
                    child: Icon(
                      Icons.person,
                      color: colorScheme.secondaryFixedDim,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appText.customer,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          picking?.partner?.shopName ?? appText.unknownShop,
                          style: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Divider(
                color: colorScheme.secondaryFixedDim.withAlpha(
                  (.2 * 255).round(),
                ),
                thickness: .5,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colorScheme.surface,
                    ),
                    child: Icon(
                      Icons.local_shipping,
                      color: colorScheme.secondaryFixedDim,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appText.shippingAddress,
                          style: textTheme.bodySmall!.copyWith(
                            color: colorScheme.secondaryFixedDim,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          picking?.partner?.address ?? appText.unknownAddress,
                          style: textTheme.bodyMedium!.copyWith(
                            color: colorScheme.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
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

  Widget _buildTop(
    Picking? picking,
    TextTheme textTheme,
    AppLocalizations appText,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          picking?.reference ?? appText.unknownReference,
          style: textTheme.headlineSmall!.copyWith(
            color: colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color:
                      picking?.status?.color.withAlpha((0.5 * 255).round()) ??
                      colorScheme.outline,
                ),
                color: picking?.status?.color.withAlpha((0.2 * 255).round()),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 10.0,
                vertical: 5.0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: picking?.status?.color,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${picking?.status != null ? picking?.status?.displayValue : ''}',
                    style: textTheme.bodySmall!.copyWith(
                      color: picking?.status?.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 15),
            Text(
              IntlUtils.formatHumanReadableTimeFromString(
                    picking?.deliveryDate,
                    Constants.mmMDdYYYYTimeDateFormat,
                  ) ??
                  "--:--",
              style: textTheme.bodySmall!.copyWith(
                color: colorScheme.secondaryFixedDim,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
