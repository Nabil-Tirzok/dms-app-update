import 'package:flutter/material.dart';

class AppDropdownField<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String hint;

  final double? width;
  final double height;
  final bool enabled;

  // Validation
  final String? Function(T?)? validator; // <--- 1. Added validator property

  // Styling
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor; // Added option to customize error border color
  final Color? textColor;
  final TextStyle? selectedTextStyle;
  final Color? hintColor;
  final double borderRadius;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final EdgeInsetsGeometry? contentPadding;

  const AppDropdownField({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.hint = "",
    this.width,
    this.height = 56,
    this.enabled = true,
    this.validator, // <--- 2. Added to constructor
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.textColor,
    this.selectedTextStyle,
    this.hintColor,
    this.borderRadius = 12,
    this.prefixIcon,
    this.suffixIcon,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: width,
      // REMOVED `height: height` here so the validation states don't cause layout overflow clips.
      // Your field height is already driven by contentPadding!
      child: DropdownButtonFormField<T>(
        value:
            value, // Preferred over initialValue for functional dynamic updates
        items: items,
        onChanged: enabled ? onChanged : null,
        validator:
            validator, // <--- 3. Hooked up into Flutter's native form system
        isExpanded: true,
        selectedItemBuilder: (BuildContext context) {
          return items.map<Widget>((DropdownMenuItem<T> item) {
            if (item.child is Text) {
              final Text textWidget = item.child as Text;
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(textWidget.data ?? "", style: selectedTextStyle),
              );
            }
            return item.child;
          }).toList();
        },
        decoration: InputDecoration(
          // Hides the standard string label so it turns the container border red silently
          errorStyle: const TextStyle(height: 0, fontSize: 0),
          isDense: true,
          filled: fillColor != null,
          fillColor: fillColor,
          hintText: hint,
          hintStyle: TextStyle(color: hintColor ?? theme.hintColor),
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          contentPadding:
              contentPadding ??
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(
              color: borderColor ?? theme.colorScheme.outline,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(
              color: focusedBorderColor ?? theme.colorScheme.primary,
              width: 2,
            ),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(color: theme.disabledColor),
          ),
          // Added explicit validation error border rules below
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(
              color: errorBorderColor ?? theme.colorScheme.error,
              width: 1.0,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadius),
            borderSide: BorderSide(
              color: errorBorderColor ?? theme.colorScheme.error,
              width: 2.0,
            ),
          ),
        ),
        style: TextStyle(
          color: textColor ?? theme.colorScheme.onSurface,
          fontSize: 16,
        ),
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
      ),
    );
  }
}
