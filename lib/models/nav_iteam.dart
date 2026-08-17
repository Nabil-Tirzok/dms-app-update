import 'package:flutter/widgets.dart';

class NavBarItem {
  final IconData icon;
  final String title;
  final Color selectedColor;
  final Color unselectedColor;
  final Widget page;

  NavBarItem({
    required this.icon,
    required this.title,
    required this.selectedColor,
    required this.unselectedColor,
    required this.page,
  });
}
