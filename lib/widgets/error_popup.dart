import 'package:flutter/material.dart';

class ErrorPopup extends StatelessWidget {
  final Widget message;
  final Widget? icon;
  final Color backgroundColor;
  final Color buttonColor;
  final Color buttonTextColor;
  final Widget buttonText;
  final VoidCallback? onPressed;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final List<BoxShadow>? boxShadow;
  final bool showCloseButton;
  final EdgeInsets padding;
  final double iconGap;

  const ErrorPopup({
    super.key,
    required this.message,
    this.icon,
    this.backgroundColor = const Color(0xFFFEF2F2),
    this.buttonColor = const Color(0xFF6A4D9B),
    this.buttonTextColor = Colors.white,
    required this.buttonText,
    this.onPressed,
    this.width,
    this.height,
    this.borderRadius,
    this.boxShadow,
    this.showCloseButton = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    this.iconGap = 5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        minHeight: height ?? 80,
        maxHeight: height ?? double.infinity,
        minWidth: width ?? 0,
        maxWidth: width ?? 360,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: borderRadius ?? BorderRadius.circular(12),
        boxShadow:
            boxShadow ??
            [
              BoxShadow(
                color: Colors.black.withAlpha((0.1 * 255).round()),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
      ),
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[icon!, SizedBox(width: iconGap)],

          Center(
            child: DefaultTextStyle(
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
              child: message,
            ),
          ),

          Spacer(),

          if (onPressed != null) ...[
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                foregroundColor: buttonTextColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                minimumSize: const Size(60, 36),
              ),
              child: DefaultTextStyle(
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: buttonTextColor,
                ),
                child: buttonText,
              ),
            ),
          ],

          // Close button (if enabled)
          if (showCloseButton) ...[
            const SizedBox(width: 8),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, size: 20),
              color: Colors.grey[600],
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              splashRadius: 20,
            ),
          ],
        ],
      ),
    );
  }
}
