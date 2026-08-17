import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/models/delivery_line.dart';
import 'package:dms_app/models/picking.dart';
import 'package:dms_app/pages/delivery/delivery_list.dart';
import 'package:dms_app/providers/delivery_provider.dart';
import 'package:dms_app/utils/animated_route.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:dms_app/utils/intl_utils.dart';
import 'package:dms_app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeliveryCompleted extends ConsumerWidget {
  final String? orderId;
  final String? shopName;
  final PickingStatus? status;
  final DateTime? deliveryTime;
  final List<DeliveryLine>? deliveryLines;

  const DeliveryCompleted({
    super.key,
    this.orderId,
    this.shopName,
    this.status,
    this.deliveryTime,
    this.deliveryLines,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ColorScheme colorScheme = Theme.of(context).colorScheme;
    TextTheme textTheme = Theme.of(context).textTheme;
    ThemeData themeData = Theme.of(context);
    AppLocalizations appText = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.close, color: colorScheme.primary),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        centerTitle: true,
        title: Text(
          appText.deliveryStatus,
          style: textTheme.headlineMedium!.copyWith(
            color: colorScheme.primary,
            fontSize: 18,
          ),
        ),
        backgroundColor: themeData.scaffoldBackgroundColor,
      ),
      backgroundColor: themeData.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, color: Colors.white, size: 40),
              ),
              SizedBox(height: 20),
              Text(
                appText.deliveryCompleted,
                style: textTheme.headlineMedium!.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              Text(
                appText.successfully,
                style: textTheme.headlineMedium!.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              SizedBox(height: 20),
              _buildItem(appText.orderId, orderId, colorScheme, textTheme),

              _buildItem(appText.shopName, shopName, colorScheme, textTheme),

              _buildItem(
                appText.deliveryType,
                status?.displayValue,
                colorScheme,
                textTheme,
              ),

              _buildItem(
                appText.deliveryTime,
                IntlUtils.formatHumanReadableTimeFromString(
                  deliveryTime,
                  Constants.ddMMYYYYTimeDateFormat,
                ),
                colorScheme,
                textTheme,
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: _listView(
                  deliveryLines,
                  colorScheme,
                  textTheme,
                  appText,
                ),
              ),

              SizedBox(height: 20),

              // AppButton(
              //   label: 'View Receipt',
              //   onPressed: () {},
              //   bgColor: colorScheme.primary,
              // ),

              // SizedBox(height: 10),
              AppButton(
                label: appText.backToOrders,
                onPressed: () {
                  ref.read(deliveryListProvider.notifier).refresh();
                  Navigator.of(context).pushAndRemoveUntil(
                    FadeRoute(page: DeliveryList()),
                    (route) => route.isFirst,
                  );
                },
                bgColor: Colors.transparent,
                textColor: colorScheme.secondary,
                borderColor: colorScheme.secondary,
                outlined: true,
              ),

              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(
    String? label,
    String? value,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          const SizedBox(height: 15),

          Divider(
            height: 1,
            thickness: 1.2,
            color: colorScheme.secondaryFixedDim.withAlpha(80),
          ),

          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                (label == null || label.isEmpty) ? 'N/A' : label,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.secondaryFixedDim,
                ),
              ),
              Text(
                (value == null || value.isEmpty) ? 'N/A' : value,
                style: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _listView(
    List<DeliveryLine>? lines,
    ColorScheme colorScheme,
    TextTheme textTheme,
    AppLocalizations appText,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 15),
            child: Text(
              "${appText.deliveryItems} (${lines?.length})",
              style: textTheme.bodyLarge!.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Divider(
            height: 1,
            thickness: 1.2,
            color: colorScheme.secondaryFixedDim.withAlpha(80),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final item = lines?[index];
              return _buildDeliveryItemCard(item, colorScheme, textTheme);
            },
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemCount: lines?.length ?? 0,
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryItemCard(
    DeliveryLine? item,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              item?.productName ?? "",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium!.copyWith(
                color: colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(width: 15),
          Text(
            "Qty: ${item?.quantityDone}",
            style: textTheme.bodyMedium!.copyWith(
              color: colorScheme.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
