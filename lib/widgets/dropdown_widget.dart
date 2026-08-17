import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

class DropdownItem {
  final String label;
  final String mark;

  DropdownItem({required this.label, required this.mark});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DropdownItem &&
          runtimeType == other.runtimeType &&
          mark == other.mark;

  @override
  int get hashCode => mark.hashCode;

  @override
  String toString() => 'DropdownItem(label: $label, mark: $mark)';
}

class SearchableDropdownField extends StatefulWidget {
  final List<DropdownItem> items;
  final TextEditingController controller; // holds label for display
  final String hint;
  final double height;
  final ColorScheme colorScheme;
  final TextStyle? textStyle;
  final void Function(DropdownItem?)? onChanged; // now returns DropdownItem
  final bool enabled;
  final VoidCallback? onTapDisabled;
  final Color? bgColor;

  const SearchableDropdownField({
    super.key,
    required this.items,
    required this.controller,
    required this.hint,
    required this.colorScheme,
    this.height = 40,
    this.textStyle,
    this.onChanged,
    this.enabled = true,
    this.onTapDisabled,
    this.bgColor = Colors.transparent,
  });

  @override
  State<SearchableDropdownField> createState() =>
      _SearchableDropdownFieldState();
}

class _SearchableDropdownFieldState extends State<SearchableDropdownField> {
  DropdownItem? _selectedItem;
  final TextEditingController searchController = TextEditingController();
  late final VoidCallback _controllerListener;

  @override
  void initState() {
    super.initState();

    // If controller already has a label, try to find matching item and select it.
    if (widget.controller.text.isNotEmpty) {
      final matched = widget.items.firstWhere(
        (it) => it.label == widget.controller.text,
        orElse: () => DropdownItem(label: '', mark: ''),
      );
      if (matched.label.isNotEmpty) _selectedItem = matched;
    }

    // Listen for external changes to controller (so controller.text stays authoritative)
    _controllerListener = () {
      final text = widget.controller.text;
      if (text.isEmpty) {
        if (_selectedItem != null) setState(() => _selectedItem = null);
        return;
      }
      final matched = widget.items.firstWhere(
        (it) => it.label == text,
        orElse: () => DropdownItem(label: '', mark: ''),
      );
      if (matched.label.isNotEmpty && _selectedItem?.mark != matched.mark) {
        setState(() => _selectedItem = matched);
      }
    };
    widget.controller.addListener(_controllerListener);
  }

  @override
  void didUpdateWidget(covariant SearchableDropdownField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // if selected item no longer exists in the new items list -> clear
    if (_selectedItem != null &&
        !widget.items.any((it) => it.mark == _selectedItem!.mark)) {
      setState(() {
        _selectedItem = null;
        widget.controller.text = '';
      });
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_controllerListener);
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: widget.enabled ? null : () => widget.onTapDisabled?.call(),
      child: AbsorbPointer(
        absorbing: !widget.enabled,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.bgColor,
            border: Border.all(
              color: Colors.black.withAlpha((.3 * 255).round()),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton2<DropdownItem>(
              isExpanded: true,
              hint: Text(
                widget.hint,
                style:
                    widget.textStyle ??
                    textTheme.bodySmall!.copyWith(
                      color: widget.colorScheme.tertiaryFixed,
                    ),
              ),

              value: _selectedItem,

              items: widget.items.map((item) {
                return DropdownMenuItem<DropdownItem>(
                  value: item,
                  child: Text(
                    item.label,
                    style:
                        widget.textStyle ??
                        textTheme.bodyLarge!.copyWith(
                          color: widget.colorScheme.tertiaryFixed,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                );
              }).toList(),

              onChanged: (DropdownItem? value) {
                setState(() {
                  _selectedItem = value;
                  if (value != null) {
                    // controller holds the label to show in the field
                    widget.controller.text = value.label;
                  } else {
                    widget.controller.text = '';
                  }
                  searchController.clear();
                });
                if (widget.onChanged != null) widget.onChanged!(value);
              },

              dropdownSearchData: DropdownSearchData(
                searchController: searchController,
                searchInnerWidget: Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextField(
                    controller: searchController,
                    style: textTheme.bodyMedium!.copyWith(
                      color: widget.colorScheme.tertiaryFixed,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      hintStyle: textTheme.bodyMedium!.copyWith(
                        color: widget.colorScheme.tertiaryFixed,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                searchInnerWidgetHeight: 50,
                searchMatchFn: (item, searchValue) {
                  return item.value!.label.toLowerCase().contains(
                    searchValue.toLowerCase(),
                  );
                },
              ),

              dropdownStyleData: DropdownStyleData(
                maxHeight: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),

              buttonStyleData: ButtonStyleData(
                padding: EdgeInsets.zero,
                height: widget.height,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
