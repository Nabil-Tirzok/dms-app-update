import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/delivery_line.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/utils/phone_dialer_opener.dart';
import 'package:dms_app/widgets/rounded_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeliveryInfo extends ConsumerStatefulWidget {
  final Picking? picking;

  const DeliveryInfo({super.key, this.picking});

  @override
  ConsumerState<DeliveryInfo> createState() => _DeliveryInfoState();
}

class _DeliveryInfoState extends ConsumerState<DeliveryInfo> {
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
    Picking? picking = widget.picking;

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
          onPressed: () => {Navigator.of(context).pop()},
        ),
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            child: Column(
              children: [
                _topCard(picking, colorScheme, textTheme, appText),
                SizedBox(height: 15),
                _deliveryInfoCard(picking, colorScheme, textTheme, appText),
                SizedBox(height: 20),
                _orderItems(
                  picking?.deliveryLines,
                  colorScheme,
                  textTheme,
                  appText,
                ),
                SizedBox(height: 10),
                _proofOfDelivery(
                  picking?.deliveryPhotoEvidences,
                  colorScheme,
                  textTheme,
                  appText,
                ),
                SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _proofOfDelivery(
    List<DeliveryPhotoEvidence>? deliveryPhotoEvidences,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha((0.10 * 255).round()),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.verified, color: colorScheme.primary),
              SizedBox(width: 10),
              Text(
                appText.proofOfDelivery,
                style: textTheme.bodyLarge!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 5),
          Divider(
            color: colorScheme.secondaryFixedDim.withAlpha((.1 * 255).round()),
            thickness: 1.2,
          ),
          SizedBox(height: 5),
          Text(
            appText.proofOfDelivery,
            style: textTheme.bodyMedium!.copyWith(
              color: colorScheme.secondaryFixedDim,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 5),
          (deliveryPhotoEvidences == null || deliveryPhotoEvidences.isEmpty)
              ? Text(appText.noImagesProvidedForEvidence)
              : SizedBox(
                  height: 70,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: deliveryPhotoEvidences.length,
                    itemBuilder: (context, index) {
                      final photo = deliveryPhotoEvidences[index];
                      return RoundedCachedImage(
                        imageUrl: photo.imageUrl ?? "",
                        height: 70,
                        width: 70,
                        borderRadius: BorderRadius.circular(25),
                      );
                    },
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 10),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _orderItems(
    List<DeliveryLine>? deliveryLines,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          appText.orderItems,
          style: textTheme.bodyMedium!.copyWith(
            color: colorScheme.onSecondaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 15),
        deliveryLines == null || deliveryLines.isEmpty
            ? Text(
                appText.noItemsFoundForDelivery,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.secondaryFixedDim.withAlpha(
                    (.3 * 255).round(),
                  ),
                ),
              )
            : ListView.builder(
                itemCount: deliveryLines.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final item = deliveryLines[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: colorScheme.secondaryFixedDim.withAlpha(
                            (.3 * 255).round(),
                          ),
                          width: 1.3,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RoundedCachedImage(
                            imageUrl: item.image ?? "",
                            width: 50,
                            height: 50,
                            borderRadius: BorderRadius.all(Radius.circular(14)),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productDisplayName ?? "-",
                                  style: textTheme.bodyMedium!.copyWith(
                                    color: colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                // SizedBox(height: 5),
                                // Text(
                                //   item.productUom ?? "",
                                //   style: textTheme.bodySmall!.copyWith(
                                //     color: colorScheme.secondaryFixedDim,
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                          Text(
                            "${appText.ord}: ",
                            style: textTheme.bodySmall!.copyWith(
                              color: colorScheme.secondaryFixedDim,
                            ),
                          ),
                          Text(
                            item.productUomQty?.toStringAsFixed(0) ?? "0",
                            style: textTheme.bodyMedium!.copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                          Text(
                            " | ",
                            style: textTheme.bodySmall!.copyWith(
                              color: colorScheme.secondaryFixedDim,
                            ),
                          ),
                          Text(
                            "${appText.del}: ",
                            style: textTheme.bodySmall!.copyWith(
                              color: colorScheme.secondaryFixedDim,
                            ),
                          ),
                          Text(
                            item.quantityDone?.toStringAsFixed(0) ?? "0",
                            style: textTheme.bodyMedium!.copyWith(
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }

  Widget _deliveryInfoCard(
    Picking? picking,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    String totalItems = picking?.deliveryLines?.length.toString() ?? "0";
    final String totalQty =
        (picking?.deliveryLines?.fold<num>(
                  0,
                  (sum, element) => sum + (element.productUomQty ?? 0),
                ) ??
                0)
            .toStringAsFixed(0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha((0.10 * 255).round()),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: picking?.status?.color.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 5.0,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: picking?.status?.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 5),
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
              Text(
                "${IntlUtils.formatHumanReadableTimeFromString(picking?.deliveryDate, Constants.ddMMYYTimeDateFormat)}",
                style: textTheme.bodySmall!.copyWith(
                  color: colorScheme.secondaryFixedDim,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _miniCard(
                  Text(
                    appText.type,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    picking?.status?.deliveryDetailsValue ?? "N/A",
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  colorScheme,
                  textTheme,
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: _miniCard(
                  Text(
                    appText.deliveredBy,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    picking?.deliveredBy != null
                        ? "${picking?.deliveredBy} (SR)"
                        : appText.unknown,
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  colorScheme,
                  textTheme,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _miniCard(
                  Text(
                    appText.totalItems,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "$totalItems ${appText.skus}",
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  colorScheme,
                  textTheme,
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: _miniCard(
                  Text(
                    appText.totalQty,
                    style: textTheme.bodySmall!.copyWith(
                      color: colorScheme.secondaryFixedDim,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "$totalQty ${appText.units}",
                    style: textTheme.bodyMedium!.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  colorScheme,
                  textTheme,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniCard(
    Text title,
    Text value,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withAlpha((.4 * 255).round()),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [title, SizedBox(height: 5), value],
      ),
    );
  }

  Widget _topCard(
    Picking? picking,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha((0.10 * 255).round()),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.storefront_rounded,
                color: colorScheme.primary,
                size: 22,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  picking?.partner?.shopName ?? appText.unknownShop,
                  style: textTheme.bodyLarge!.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Color(0xFF4F868F).withAlpha((.1 * 255).round()),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        openDialer(picking?.partner?.phone ?? "0000");
                      },
                      child: Icon(
                        Icons.call,
                        color: Color(0xFF4F868F),
                        size: 18,
                      ),
                    ),
                    SizedBox(width: 3),
                    Text(
                      appText.call,
                      style: textTheme.bodySmall!.copyWith(
                        color: Color(0xFF4F868F),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${appText.type}: ",
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.secondaryFixedDim,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: 5),
              Text(
                "${picking?.partner?.userRole?.displayName}",
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.secondaryFixedDim,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Divider(thickness: .5),
          SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                color: colorScheme.secondaryFixedDim,
                size: 20,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  picking?.partner?.address ?? appText.unknownAddress,
                  style: textTheme.bodyMedium!.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
