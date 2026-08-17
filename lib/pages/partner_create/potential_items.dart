import 'package:flutter/material.dart';

class PotentialSelector extends StatefulWidget {
  final List<String> items;
  final Color backgroundColor;
  final Color selectedBgColor;
  final double height;
  final double itemWidth;
  final BorderRadius borderRadius;
  final List<BoxShadow>? boxShadow;
  final TextEditingController controller;

  const PotentialSelector({
    super.key,
    required this.items,
    required this.selectedBgColor,
    required this.backgroundColor,
    this.boxShadow,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.height = 50,
    this.itemWidth = 100,
    required this.controller,
  });

  @override
  State<PotentialSelector> createState() => _PotentialSelectorState();
}

class _PotentialSelectorState extends State<PotentialSelector> {
  int? selectedIndex;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: BorderRadius.circular(25),
      ),
      padding: const EdgeInsets.all(6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(widget.items.length, (index) {
          final isSelected = selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                if (selectedIndex == index) {
                  selectedIndex = null;
                  widget.controller.text = "";
                } else {
                  selectedIndex = index;
                  widget.controller.text = widget.items[index];
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              height: widget.height - 6,
              width: widget.itemWidth,
              decoration: BoxDecoration(
                color: isSelected ? widget.selectedBgColor : Colors.transparent,
                borderRadius: widget.borderRadius,
                boxShadow: isSelected ? widget.boxShadow : [],
              ),
              child: AnimatedScale(
                scale: isSelected ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Center(
                  child: Text(
                    widget.items[index],
                    style: textTheme.bodyLarge!.copyWith(
                      color: colorScheme.primaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
