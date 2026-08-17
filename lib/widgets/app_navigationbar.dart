import 'package:dms_app/models/nav_iteam.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CrystalNavigationBar extends StatelessWidget {
  final int currentIndex;
  final List<NavBarItem> items;
  final Function(int) onTap;
  final Color backgroundColor;
  final Color? indicatorColor;
  final double height;
  final double borderRadius;
  final double iconSize;
  final double fontSize;
  final bool showUnselectedLabel;

  const CrystalNavigationBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
    this.backgroundColor = Colors.white,
    this.indicatorColor,
    this.height = 65.0,
    this.borderRadius = 25.0,
    this.iconSize = 28.0,
    this.fontSize = 10,
    this.showUnselectedLabel = true,
  }) : assert(items.length >= 2, "You need at least 2 items for the navbar");

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((0.1 * 255).round()),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 500),
            curve: Curves.elasticOut,
            alignment: Alignment(
              -1 + (currentIndex / (items.length - 1)) * 2,
              0,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                double itemWidth = constraints.maxWidth / items.length;
                return Container(
                  width: itemWidth,
                  height: height,
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color:
                        indicatorColor ??
                        Colors.grey.withAlpha((0.1 * 255).round()),
                    borderRadius: BorderRadius.circular(borderRadius - 4),
                  ),
                );
              },
            ),
          ),

          Row(
            children: items.asMap().entries.map((entry) {
              final int index = entry.key;
              final NavBarItem item = entry.value;
              final bool isSelected = index == currentIndex;

              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onTap(index);
                  },
                  child: SizedBox(
                    height: height,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: isSelected ? 1.0 : 0.0),
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      builder: (context, value, child) {
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Transform.scale(
                              scale: 1.0 + (value * 0.2),
                              child: Icon(
                                item.icon,
                                size: iconSize,
                                color: Color.lerp(
                                  item.unselectedColor,
                                  item.selectedColor,
                                  value,
                                ),
                              ),
                            ),

                            const SizedBox(height: 4),

                            Opacity(
                              opacity: isSelected
                                  ? value.clamp(0.0, 1.0)
                                  : (showUnselectedLabel ? 1.0 : 0.0),
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  color: isSelected
                                      ? item.selectedColor
                                      : item.unselectedColor,
                                  fontSize: fontSize,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
