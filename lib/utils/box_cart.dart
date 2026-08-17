import 'package:flutter/material.dart';

class BoxCart extends StatelessWidget {
  final Widget icon;
  final String label;
  final double height;
  final double width;
  final Color? labelColor;
  final Color? iconBgColor;
  final Widget? alertInfo;
  final Color bgColor;
  final bool outlined;

  const BoxCart({
    super.key,
    required this.icon,
    this.iconBgColor,
    required this.label,
    required this.height,
    this.width = double.infinity,
    this.labelColor,
    this.alertInfo,
    required this.bgColor,
    this.outlined = true,
  });

  @override
  Widget build(BuildContext context) {
    ThemeData themeData = Theme.of(context);
    TextTheme appText = themeData.textTheme;
    ColorScheme colorScheme = themeData.colorScheme;

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(25),
        border: outlined
            ? Border.all(
                color: colorScheme.secondaryFixedDim.withAlpha(
                  (.2 * 255).round(),
                ),
                width: 1,
              )
            : null,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 5),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: iconBgColor ?? Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: icon,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label.replaceFirst(' ', '\n'),
                    style: appText.bodySmall!.copyWith(
                      color: labelColor ?? colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),

          if (alertInfo != null)
            Positioned(top: 8, right: 8, child: alertInfo!),
        ],
      ),
    );
  }
}
