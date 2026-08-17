import 'package:flutter/material.dart';

class AppColors extends ThemeExtension<AppColors> {
  final Color primaryButtonText;
  final Color secondaryButtonText;
  final Color dangerButtonText;
  final Color titleText;
  final Color tertiaryText;
  final Color navActiveColor;
  final Color navInactiveColor;

  const AppColors({
    required this.primaryButtonText,
    required this.secondaryButtonText,
    required this.dangerButtonText,
    required this.titleText,
    required this.tertiaryText,
    required this.navActiveColor,
    required this.navInactiveColor,
  });

  @override
  AppColors copyWith({
    Color? primaryButtonText,
    Color? secondaryButtonText,
    Color? dangerButtonText,
    Color? titleText,
    Color? tertiaryText,
    Color? navActiveColor,
    Color? navInactiveColor,
  }) {
    return AppColors(
      primaryButtonText: primaryButtonText ?? this.primaryButtonText,
      secondaryButtonText: secondaryButtonText ?? this.secondaryButtonText,
      dangerButtonText: dangerButtonText ?? this.dangerButtonText,
      titleText: titleText ?? this.titleText,
      tertiaryText: tertiaryText ?? this.tertiaryText,
      navActiveColor: navActiveColor ?? this.navActiveColor,
      navInactiveColor: navActiveColor ?? this.navInactiveColor,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      primaryButtonText: Color.lerp(
        primaryButtonText,
        other.primaryButtonText,
        t,
      )!,
      secondaryButtonText: Color.lerp(
        secondaryButtonText,
        other.secondaryButtonText,
        t,
      )!,
      dangerButtonText: Color.lerp(
        dangerButtonText,
        other.dangerButtonText,
        t,
      )!,
      titleText: Color.lerp(titleText, other.titleText, t)!,
      tertiaryText: Color.lerp(tertiaryText, other.tertiaryText, t)!,
      navActiveColor: Color.lerp(navActiveColor, other.tertiaryText, t)!,
      navInactiveColor: Color.lerp(navInactiveColor, other.tertiaryText, t)!,
    );
  }
}
