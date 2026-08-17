import 'package:flutter/material.dart';

enum SnackBarType { error, success, warning, info }

class CustomSnackBar {
  static SnackBar show({
    required BuildContext context,
    required String message,
    SnackBarType type = SnackBarType.error,
    Widget? icon,
    String? actionLabel,
    VoidCallback? onActionPressed,
    Duration duration = const Duration(seconds: 4),
    bool showCloseIcon = false, // Controlled manually below
    SnackBarBehavior behavior = SnackBarBehavior.floating,
    EdgeInsets? margin,
    double? width,
    BorderRadius? borderRadius,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = _getColorsForType(type, colorScheme);
    final messenger = ScaffoldMessenger.of(context);

    final snackBar = SnackBar(
      showCloseIcon: false,
      padding: EdgeInsets.zero,
      content: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.backgroundColor,
          borderRadius: borderRadius ?? BorderRadius.circular(12),
          border: Border.all(
            color: colors.iconColor.withAlpha((0.15 * 255).round()),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.iconColor.withAlpha((0.08 * 255).round()),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // 1. Noticeable Left Accent Bar
              Container(width: 6, color: colors.iconColor),
              const SizedBox(width: 12),

              // 2. Icon
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: icon ?? _getDefaultIcon(type, colors.iconColor),
              ),
              const SizedBox(width: 12),

              // 3. Message
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: colors.textColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              // Action Button if exists
              if (actionLabel != null)
                TextButton(
                  onPressed: onActionPressed ?? () {},
                  child: Text(
                    actionLabel,
                    style: TextStyle(
                      color: colors.actionColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              // 4. Polished Custom Close Button
              if (showCloseIcon)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Center(
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(100),
                        // Soft matching hover/splash effect
                        hoverColor: colors.iconColor.withAlpha(
                          (0.08 * 255).round(),
                        ),
                        splashColor: colors.iconColor.withAlpha(
                          (0.12 * 255).round(),
                        ),
                        onTap: () {
                          messenger.clearSnackBars();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6.0),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            // Subtle background pod matching the snackbar variant tone
                            color: colors.iconColor.withAlpha(
                              (0.1 * 255).round(),
                            ),
                          ),
                          child: Icon(
                            Icons
                                .close_rounded, // Sleeker rounded asset variant
                            size: 16,
                            color: colors.textColor.withAlpha(
                              (0.6 * 255).round(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (!showCloseIcon) const SizedBox(width: 8),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: behavior,
      duration: duration,
      margin: margin ?? const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? BorderRadius.circular(12),
      ),
    );

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);

    return snackBar;
  }

  static void showError(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onActionPressed,
    bool showCloseIcon = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context: context,
      message: message,
      type: SnackBarType.error,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
      showCloseIcon: showCloseIcon,
      duration: duration,
    );
  }

  static void showSuccess(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onActionPressed,
    bool showCloseIcon = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context: context,
      message: message,
      type: SnackBarType.success,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
      showCloseIcon: showCloseIcon,
      duration: duration,
    );
  }

  static void showWarning(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onActionPressed,
    bool showCloseIcon = false,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(
      context: context,
      message: message,
      type: SnackBarType.warning,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
      showCloseIcon: showCloseIcon,
      duration: duration,
    );
  }

  static void showInfo(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onActionPressed,
    bool showCloseIcon = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context: context,
      message: message,
      type: SnackBarType.info,
      actionLabel: actionLabel,
      onActionPressed: onActionPressed,
      showCloseIcon: showCloseIcon,
      duration: duration,
    );
  }

  static _SnackBarColors _getColorsForType(
    SnackBarType type,
    ColorScheme colorScheme,
  ) {
    switch (type) {
      case SnackBarType.error:
        return _SnackBarColors(
          backgroundColor: const Color(0xFFFFF1F2),
          textColor: const Color(0xFF9F1239),
          iconColor: const Color(0xFFE11D48),
          actionColor: const Color(0xFFE11D48),
        );
      case SnackBarType.success:
        return _SnackBarColors(
          backgroundColor: const Color(0xFFF0FDF4),
          textColor: const Color(0xFF166534),
          iconColor: const Color(0xFF16A34A),
          actionColor: const Color(0xFF16A34A),
        );
      case SnackBarType.warning:
        return _SnackBarColors(
          backgroundColor: const Color(0xFFFFFBEB),
          textColor: const Color(0xFF92400E),
          iconColor: const Color(0xFFF59E0B),
          actionColor: const Color(0xFFF59E0B),
        );
      case SnackBarType.info:
        return _SnackBarColors(
          backgroundColor: const Color(0xFFF0F9FF),
          textColor: const Color(0xFF075985),
          iconColor: const Color(0xFF0EA5E9),
          actionColor: const Color(0xFF0EA5E9),
        );
    }
  }

  static Widget _getDefaultIcon(SnackBarType type, Color iconColor) {
    IconData iconData;
    switch (type) {
      case SnackBarType.error:
        iconData = Icons.error_outline_sharp;
        break;
      case SnackBarType.success:
        iconData = Icons.check_circle;
        break;
      case SnackBarType.warning:
        iconData = Icons.warning_rounded;
        break;
      case SnackBarType.info:
        iconData = Icons.info_rounded;
        break;
    }
    return Icon(iconData, color: iconColor, size: 28);
  }
}

class _SnackBarColors {
  final Color backgroundColor;
  final Color textColor;
  final Color iconColor;
  final Color actionColor;
  _SnackBarColors({
    required this.backgroundColor,
    required this.textColor,
    required this.iconColor,
    required this.actionColor,
  });
}
