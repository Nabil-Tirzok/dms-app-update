import 'package:dms_app/l10n/app_localizations.dart';
import 'package:dms_app/utils/constants.dart';
import 'package:flutter/material.dart';

class SummaryWidget extends StatefulWidget {
  final int? orders;
  final int? delivered;
  final int? pending;
  final int? cancelled;

  const SummaryWidget({
    super.key,
    required this.orders,
    required this.delivered,
    required this.pending,
    required this.cancelled,
  });

  @override
  State<SummaryWidget> createState() => _SummaryWidgetState();
}

class _SummaryWidgetState extends State<SummaryWidget> {
  int? selectedIndex;

  Widget summaryItem({
    required Widget icon,
    required String label,
    required int? value,
    required Color bgColor,
    required bool isExpanded,
    required TextStyle textStyle,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 8),

            if (isExpanded) ...[
              Text(label, style: textStyle),
              const SizedBox(width: 6),
            ],

            Text(value?.toString() ?? "-", style: textStyle),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ThemeData themeData = Theme.of(context);
    ColorScheme colorScheme = themeData.colorScheme;
    TextTheme textTheme = themeData.textTheme;
    AppLocalizations appText = AppLocalizations.of(context)!;
    final Size screenSize = MediaQuery.of(context).size;
    final widthRatio = screenSize.width / Constants.baseScreenWidth;

    final items = [
      {
        "icon": Icon(
          Icons.shopping_cart_outlined,
          size: 22 * widthRatio,
          color: colorScheme.tertiaryFixed,
        ),
        "label": "${appText.orders}:",
        "value": widget.orders,
        "bg": colorScheme.surfaceContainer,
      },
      {
        "icon": Icon(
          Icons.local_shipping_outlined,
          size: 22 * widthRatio,
          color: colorScheme.secondary,
        ),
        "label": "${appText.delivered}:",
        "value": widget.delivered,
        "bg": colorScheme.surfaceContainer,
      },
      {
        "icon": Icon(
          Icons.watch_later_outlined,
          size: 22 * widthRatio,
          color: colorScheme.tertiaryFixed,
        ),
        "label": "${appText.pending}:",
        "value": widget.pending,
        "bg": colorScheme.surfaceContainer,
      },
      {
        "icon": Icon(
          Icons.cancel_outlined,
          size: 22 * widthRatio,
          color: colorScheme.error,
        ),
        "label": "${appText.cancelled}:",
        "value": widget.cancelled,
        "bg": colorScheme.surfaceContainer,
      },
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isExpanded = selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                // If tapping the same item → collapse it
                if (isExpanded) {
                  selectedIndex = null;
                } else {
                  selectedIndex = index;
                }
              });
            },
            child: Padding(
              padding: const EdgeInsets.only(right: 10),
              child: summaryItem(
                icon: item["icon"] as Widget,
                label: item["label"] as String,
                value: item["value"] as int?,
                bgColor: item["bg"] as Color,
                isExpanded: isExpanded,
                textStyle: textTheme.bodyMedium!.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
