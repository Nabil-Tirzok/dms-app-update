import 'package:flutter/material.dart';

class ColorConstants {
  // Light theme
  static final Color lightPrimaryColor = const Color(0xFF473472);

  static final Color lightOnPrimaryColor = const Color(0xFFFFFFFF);

  // Lighter shade of primary for containers (e.g., "Create Order" card)
  // CORRECTED: Should be a tint of primary (not blue)
  static final Color lightPrimaryContainerColor = const Color(
    0xFF6A4D9B,
  ); // Light purple

  // Page background (subtle mint/very light)
  static final Color lightScaffoldBackground = const Color(0xFFF3F8F9);

  // Cards, dialogs, panels (surfaces)
  static final Color lightSurfaceColor = const Color(0xFFFFFFFF);
  static final Color lightOnSurfaceColor = const Color(0xFFE2E8F0);
  static final Color lightSurfaceContainer = const Color(0xFFE9F3F4);

  // Secondary brand color (for secondary elements like "Stock Alerts" icon)
  static final Color lightSecondaryColor = const Color(
    0xFF87BAC3,
  ); // The blue accent

  static final Color lightTertiaryFixedDim = const Color(0xFFCDE3E6);

  // Text/icons on secondary surfaces
  static final Color lightOnSecondaryColor = const Color(0xFFFFFFFF);
  static final Color lightSecondaryFixedColor = const Color(0xFFF3F4F6);
  static final Color lightOnSecondaryFixedDim = const Color(0xFF96919F);

  // Container for secondary elements (e.g., "Today's Sales" card background)
  static final Color lightSecondaryContainerColor = const Color(0xFFE9F3F4);

  // Text/icons on secondary containers
  static final Color lightOnSecondaryContainerColor = const Color(0xFF121212);

  // Tertiary color (lighter purple accents)
  static final Color lightTertiaryFixed = const Color(0xFF6977AB);
  static final Color lightTertiaryColor = const Color(0xFFEDEFF5);
  static final Color lightOnTertiaryColor = const Color(0xFF53629E);
  static final Color lightOnTertiaryFixedColor = const Color(0xFFC1CaDD);

  // Offline status notice
  static final Color lightOfflineNoticeBackground = const Color(0xFFF0ECF7);
  static final Color lightOfflineNoticeForeground = const Color(0xFF473472);

  static const Color lightOnSurfaceVariantColor = Color(0xFF686473);
  static const Color lightOutlineVariantColor = Color(0xFFE2E8F0);

}
