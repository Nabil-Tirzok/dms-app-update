import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';

typedef SuggestionBuilder<T> =
    Widget Function(BuildContext context, T suggestion);

typedef SuggestionCallback<T> = Future<List<T>> Function(String query);

class AppTypeAheadField<T> extends StatelessWidget {
  const AppTypeAheadField({
    super.key,
    required this.controller,
    required this.onSelected,
    required this.suggestionsCallback,
    required this.itemBuilder,
    this.hintText,
    this.enabled = true,
    this.debounceDuration = const Duration(milliseconds: 500),
    this.prefixIcon,
    this.noItemsFoundText,
  });

  final TextEditingController controller;
  final SuggestionCallback<T> suggestionsCallback;
  final ValueChanged<T> onSelected;
  final SuggestionBuilder<T> itemBuilder;

  final String? hintText;
  final bool enabled;
  final Duration debounceDuration;
  final Widget? prefixIcon;
  final String? noItemsFoundText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return TypeAheadField<T>(
      debounceDuration: debounceDuration,

      onSelected: onSelected,

      suggestionsCallback: enabled ? suggestionsCallback : (_) async => <T>[],

      itemBuilder: itemBuilder,

      builder: (context, textController, focusNode) {
        if (textController.text != controller.text) {
          textController.value = controller.value;
        }

        return TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: prefixIcon,
            filled: true,
            fillColor: colorScheme.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colorScheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colorScheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
            ),
          ),
        );
      },

      decorationBuilder: (context, child) {
        return Material(
          elevation: 8,
          borderRadius: BorderRadius.circular(14),
          color: colorScheme.surface,
          child: child,
        );
      },

      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          noItemsFoundText ?? 'No results found',
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withAlpha((0.6 * 255).round()),
          ),
        ),
      ),
    );
  }
}
