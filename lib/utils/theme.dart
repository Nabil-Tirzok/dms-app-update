import 'package:dms_app/providers/theme_provider.dart';
import 'package:dms_app/utils/color_constants.dart';
import 'package:flutter/material.dart';

class AppThemes {
  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: ColorConstants.lightScaffoldBackground,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: ColorConstants.lightPrimaryColor,
      selectionColor: ColorConstants.lightPrimaryColor.withAlpha(
        (0.3 * 255).round(),
      ),
      selectionHandleColor: ColorConstants.lightPrimaryColor,
    ),

    colorScheme: ColorScheme.light(
      primary: ColorConstants.lightPrimaryColor,
      onPrimary: ColorConstants.lightOnPrimaryColor,
      primaryContainer: ColorConstants.lightPrimaryContainerColor,
      onPrimaryContainer: ColorConstants.lightOnPrimaryColor,

      secondary: ColorConstants.lightSecondaryColor,
      onSecondary: ColorConstants.lightOnSecondaryColor,
      secondaryContainer: ColorConstants.lightSecondaryContainerColor,
      onSecondaryContainer: ColorConstants.lightOnSecondaryContainerColor,
      secondaryFixed: ColorConstants.lightSecondaryFixedColor,
      secondaryFixedDim: ColorConstants.lightOnSecondaryFixedDim,

      tertiary: ColorConstants.lightTertiaryColor,
      onTertiary: ColorConstants.lightOnTertiaryColor,
      tertiaryFixed: ColorConstants.lightTertiaryFixed,
      tertiaryFixedDim: ColorConstants.lightTertiaryFixedDim,
      onTertiaryFixedVariant: ColorConstants.lightOnTertiaryFixedColor,
      tertiaryContainer: ColorConstants.lightTertiaryColor.withAlpha(
        (0.3 * 255).round(),
      ),
      onTertiaryContainer: ColorConstants.lightOnTertiaryColor,

      surface: ColorConstants.lightSurfaceColor,
      onSurface: ColorConstants.lightOnSurfaceColor,
      surfaceContainerHighest: ColorConstants
          .lightSecondaryContainerColor, // Using your light blue as variant
      onSurfaceVariant: ColorConstants.lightOnSurfaceColor,
      surfaceContainer: ColorConstants.lightSurfaceContainer,

      error: Colors.red,
      onError: Colors.white,
      errorContainer: Color(0xFFFEF2F2),

      outline: Color(0xFFBEC2D1),
      outlineVariant: Color(0xFFE9F3F4),

      shadow: Colors.black.withAlpha((0.05 * 255).round()),
      inverseSurface: Color(0xFF121212),
      onInverseSurface: Colors.white,
      inversePrimary: ColorConstants.lightPrimaryColor,
    ),

    // Additional theme properties
    appBarTheme: AppBarTheme(
      backgroundColor: ColorConstants.lightPrimaryColor,
      foregroundColor: ColorConstants.lightOnPrimaryColor,
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    ),

    buttonTheme: ButtonThemeData(
      buttonColor: ColorConstants.lightPrimaryColor,
      textTheme: ButtonTextTheme.primary,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorConstants.lightPrimaryColor,
        foregroundColor: ColorConstants.lightOnPrimaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ColorConstants.lightPrimaryColor,
        side: BorderSide(color: ColorConstants.lightPrimaryColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ColorConstants.lightPrimaryColor,
      ),
    ),

    // For consistent text styling
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: ColorConstants.lightOnPrimaryColor,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: ColorConstants.lightOnSurfaceColor,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        color: ColorConstants.lightOnPrimaryColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        color: ColorConstants.lightSecondaryColor,
      ),
    ),
  );

  static ThemeData getThemeData(AppThemeType themeType) {
    switch (themeType) {
      case AppThemeType.light:
        return lightTheme;
      // case AppThemeType.dark:
      //   return darkTheme;
      // case AppThemeType.theme1:
      //   return theme1;
      // case AppThemeType.theme2:
      //   return theme2;
      default:
        return lightTheme;
    }
  }
}
