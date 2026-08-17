import 'package:dms_app/utils/constants.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguageType { none, bangla, english }

class LanguageNotifier extends StateNotifier<AppLanguageType> {
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  LanguageNotifier() : super(AppLanguageType.none) {
    _loadInitState();
  }

  static final _key = Constants.storageLanguagePrefKey;

  Future<void> _loadInitState() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value == null) {
      state = AppLanguageType.none;
      return;
    }

    try {
      state = AppLanguageType.values.byName(value);
    } catch (_) {
      state = AppLanguageType.none;
    } finally {
      _isInitialized = true;
    }
  }

  Future<void> setLanguage(AppLanguageType type) async {
    state = type;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, type.name);
  }
}

final languageProvider =
    StateNotifierProvider<LanguageNotifier, AppLanguageType>(
      (ref) => LanguageNotifier(),
    );
