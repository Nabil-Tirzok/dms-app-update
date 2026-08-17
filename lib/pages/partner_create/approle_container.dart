import 'package:flutter/material.dart';

class ApproleContainer extends StatelessWidget {
  final IconData icon;
  final String label;
  final Border border;

  const ApproleContainer({
    super.key,
    required this.icon,
    required this.label,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final themeData = Theme.of(context);
    final colorScheme = themeData.colorScheme;
    final textTheme = themeData.textTheme;

    return Container(
      padding: EdgeInsets.all(10),
      height: 100,
      width: 113,
      decoration: BoxDecoration(
        color: colorScheme.secondary.withAlpha((.4 * 255).round()),
        borderRadius: BorderRadius.circular(25),
        border: border,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: colorScheme.primary, size: 30),
          SizedBox(height: 15),
          Text(
            label,
            style: textTheme.bodyLarge!.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
