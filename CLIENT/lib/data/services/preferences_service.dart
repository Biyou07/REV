import 'package:shared_preferences/shared_preferences.dart';

/// Service to manage user preferences (theme and language)
/// Uses SharedPreferences to persist settings locally on device
class PreferencesService {
  /// Load user preferences from SharedPreferences
  /// Returns a map with 'theme' and 'language' keys
  /// Returns null if no preferences are saved
  Future<Map<String, dynamic>?> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('theme');
    final language = prefs.getString('language');
    
    if (theme == null && language == null) return null;

    return {
      if (theme != null) 'theme': theme,
      if (language != null) 'language': language,
    };
  }

  /// Save theme preference to SharedPreferences
  Future<void> saveTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);
  }

  /// Save language preference to SharedPreferences
  Future<void> saveLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', languageCode);
  }

  /// Save both theme and language preferences at once
  Future<void> savePreferences({String? theme, String? language}) async {
    final prefs = await SharedPreferences.getInstance();
    if (theme != null) {
      await prefs.setString('theme', theme);
    }
    if (language != null) {
      await prefs.setString('language', language);
    }
  }
}
