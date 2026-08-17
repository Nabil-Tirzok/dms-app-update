import 'package:flutter/material.dart';

class AppTopFilter extends StatefulWidget {
  final List<AppTopFilterData> data;
  final void Function(AppTopFilterData?) onSelected;
  final Color selectedBgColor;
  final Color nonSelectedBgColor;
  final TextStyle selectedTextStyle;
  final TextStyle nonSelectedTextStyle;
  final BorderRadius borderRadius;

  final String? selectedValue;
  final double spaceBetweenElement;

  const AppTopFilter({
    super.key,
    required this.data,
    required this.onSelected,
    required this.selectedBgColor,
    required this.nonSelectedBgColor,
    required this.selectedTextStyle,
    required this.nonSelectedTextStyle,
    required this.borderRadius,
    this.selectedValue,
    this.spaceBetweenElement = 4,
  });

  @override
  State<AppTopFilter> createState() => _AppTopFilterState();
}

class _AppTopFilterState extends State<AppTopFilter> {
  AppTopFilterData? _internalSelected;

  bool get _isControlled => widget.selectedValue != null;

  @override
  void initState() {
    super.initState();
    if (!_isControlled) {
      _internalSelected = null;
    }
  }

  @override
  void didUpdateWidget(covariant AppTopFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedValue != widget.selectedValue && !_isControlled) {}
  }

  AppTopFilterData? _selectedFromParent() {
    if (!_isControlled) return null;
    final matches = widget.data
        .where((e) => e.value == widget.selectedValue)
        .toList();
    return matches.isNotEmpty ? matches.first : null;
  }

  Widget _buildItem(int index) {
    final item = widget.data[index];
    final bool isSelected = _isControlled
        ? (_selectedFromParent()?.value == item.value)
        : (_internalSelected?.value == item.value);

    return Material(
      color: Colors.transparent,
      borderRadius: widget.borderRadius,
      child: InkWell(
        borderRadius: widget.borderRadius,
        onTap: () {
          if (!_isControlled) {
            setState(() => _internalSelected = item);
          }
          widget.onSelected.call(item);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: isSelected
                ? widget.selectedBgColor
                : widget.nonSelectedBgColor,
            borderRadius: widget.borderRadius,
          ),
          child: Text(
            item.label,
            style: isSelected
                ? widget.selectedTextStyle
                : widget.nonSelectedTextStyle,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(
          widget.data.length,
          (index) => Padding(
            padding: EdgeInsets.only(right: widget.spaceBetweenElement),
            child: _buildItem(index),
          ),
        ),
      ),
    );
  }
}

class AppTopFilterData {
  String label;
  String? value;

  AppTopFilterData({required this.label, required this.value});
}
