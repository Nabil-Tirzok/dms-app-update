import 'package:flutter/material.dart';

class GlowyChip extends StatefulWidget {
  final String label;
  final bool isSelected;
  final Color selectedColor;
  final Color borderColor;
  final Color shadowColor;
  final TextStyle selectedTextStyle;
  final TextStyle textStyle;

  const GlowyChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.selectedColor,
    required this.borderColor,
    required this.shadowColor,
    required this.selectedTextStyle,
    required this.textStyle,
  });

  @override
  State<GlowyChip> createState() => _GlowyChipState();
}

class _GlowyChipState extends State<GlowyChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _glowAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    // Start animation if initially selected
    if (widget.isSelected) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.forward();
      });
    }
  }

  @override
  void didUpdateWidget(covariant GlowyChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isSelected != oldWidget.isSelected) {
      if (widget.isSelected) {
        _controller.forward(from: 0.0);
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        final animValue = widget.isSelected ? _glowAnimation.value : 0.0;

        return Transform.scale(
          scale: widget.isSelected ? 1.0 + (0.08 * animValue) : 1.0,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? widget.selectedColor
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: widget.borderColor,
                width: widget.isSelected ? 1.5 : 1,
              ),
              boxShadow: widget.isSelected
                  ? [
                      // Tight inner glow
                      BoxShadow(
                        color: widget.shadowColor.withOpacity(0.6 * animValue),
                        blurRadius: 8 * animValue,
                        spreadRadius: 2 * animValue,
                      ),
                      // Medium glow
                      BoxShadow(
                        color: widget.shadowColor.withOpacity(0.5 * animValue),
                        blurRadius: 20 * animValue,
                        spreadRadius: 6 * animValue,
                        offset: const Offset(0, 2),
                      ),
                      // Outer glow
                      BoxShadow(
                        color: widget.shadowColor.withOpacity(0.35 * animValue),
                        blurRadius: 35 * animValue,
                        spreadRadius: 10 * animValue,
                        offset: const Offset(0, 3),
                      ),
                      // Far reaching glow
                      BoxShadow(
                        color: widget.shadowColor.withOpacity(0.2 * animValue),
                        blurRadius: 50 * animValue,
                        spreadRadius: 15 * animValue,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              widget.label,
              style: widget.isSelected
                  ? widget.selectedTextStyle
                  : widget.textStyle,
            ),
          ),
        );
      },
    );
  }
}
