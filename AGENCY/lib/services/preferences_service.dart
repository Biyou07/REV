import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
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

  Future<void> saveTheme(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme', theme);
  }

  Future<void> saveLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', languageCode);
  }
}
