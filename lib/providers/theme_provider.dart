import 'package:flutter_riverpod/legacy.dart';

enum AppThemeType { light }

class ThemeNotifier extends StateNotifier<AppThemeType> {
  ThemeNotifier() : super(AppThemeType.light);

  void setTheme(AppThemeType theme) {
    state = theme;
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, AppThemeType>(
  (ref) => ThemeNotifier(),
);
