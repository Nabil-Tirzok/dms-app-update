import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatelessWidget {
  final String hint;
  final bool obscureText;
  final Widget? prefix;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final VoidCallback? prefixIconOnTap;
  final VoidCallback? suffixIconOnTap;
  final double? width;
  final double height;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  // Visual customization
  final Color? hintColor;
  final Color? textColor;
  final Color? prefixIconColor;
  final Color? suffixIconColor;
  final Color? fillColor;
  final Color? enabledBorderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double borderRadius;
  final double textFontSize;
  final FontWeight textFontWeight;
  final double iconSize;
  final double? hintSize;
  final EdgeInsets? padding;
  final FontWeight hintFontWeight;

  final double borderWidth;
  final double focusedBorderWidth;

  // State
  final bool enabled;

  final String? initialValue;
  final void Function(String)? onChanged;
  final FocusNode? focusNode;

  const AppTextField({
    super.key,
    required this.hint,
    this.obscureText = false,
    this.prefix,
    this.controller,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixIconOnTap,
    this.suffixIconOnTap,
    this.width,
    this.height = 56.0,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.hintColor,
    this.textColor,
    this.prefixIconColor,
    this.suffixIconColor,
    this.fillColor,
    this.enabledBorderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderRadius = 12.0,
    this.textFontSize = 16,
    this.textFontWeight = FontWeight.normal,
    this.iconSize = 24.0,
    this.hintSize,
    this.padding,
    this.hintFontWeight = FontWeight.w500,
    this.borderWidth = 1.0,
    this.focusedBorderWidth = 2.0,
    this.enabled = true,
    this.initialValue,
    this.onChanged,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Dynamic vertical padding based on height
    final double verticalPadding = (height - 40) / 2;

    final bool isDisabled = !enabled;
    final double opacity = enabled ? 1.0 : 0.45;

    return Opacity(
      opacity: opacity,
      child: IgnorePointer(
        ignoring: isDisabled,
        child: SizedBox(
          height: height,
          width: width,
          child: TextFormField(
            initialValue: initialValue,
            onChanged: onChanged,
            controller: controller,
            focusNode: focusNode,
            obscureText: obscureText,
            validator: validator,
            enabled: enabled,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            style: TextStyle(
              color: (textColor ?? theme.colorScheme.onSurface).withAlpha(
                (opacity * 255).round(),
              ),
              fontSize: textFontSize,
              fontWeight: textFontWeight,
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              prefix: prefix,
              hintStyle: TextStyle(
                color: hintColor,
                fontSize: hintSize ?? 14.0,
                fontWeight: hintFontWeight,
              ),
              filled: fillColor != null,
              fillColor: fillColor,

              contentPadding:
                  padding ??
                  EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: verticalPadding.clamp(8.0, 60.0),
                  ),

              // Prefix Icon
              prefixIcon: prefixIcon == null
                  ? null
                  : GestureDetector(
                      onTap: enabled ? prefixIconOnTap : null,
                      child: IconTheme(
                        data: IconThemeData(
                          color:
                              (prefixIconColor ??
                                      theme.colorScheme.onSurfaceVariant)
                                  .withAlpha((opacity * 255).round()),
                          size: iconSize,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 10, right: 3),
                          child: prefixIcon,
                        ),
                      ),
                    ),

              // Suffix Icon
              suffixIcon: suffixIcon == null
                  ? null
                  : GestureDetector(
                      onTap: enabled ? suffixIconOnTap : null,
                      child: IconTheme(
                        data: IconThemeData(
                          color:
                              (suffixIconColor ??
                                      theme.colorScheme.onSurfaceVariant)
                                  .withAlpha((opacity * 255).round()),
                          size: iconSize,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: suffixIcon,
                        ),
                      ),
                    ),

              prefixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 48,
              ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 48,
              ),

              // BORDERS WITH CUSTOM WIDTH
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: enabledBorderColor ?? theme.colorScheme.outline,
                  width: borderWidth,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: theme.disabledColor,
                  width: borderWidth,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: focusedBorderColor ?? theme.colorScheme.primary,
                  width: focusedBorderWidth,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: errorBorderColor ?? theme.colorScheme.error,
                  width: borderWidth,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(borderRadius),
                borderSide: BorderSide(
                  color: errorBorderColor ?? theme.colorScheme.error,
                  width: focusedBorderWidth,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
