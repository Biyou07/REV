import 'package:shared_preferences/shared_preferences.dart';

/// Service to manage saved login credentials for auto-login
class CredentialsService {
  static const String _emailKey = 'saved_email';
  static const String _passwordKey = 'saved_password';
  static const String _rememberMeKey = 'remember_me';

  /// Save login credentials to SharedPreferences
  Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email);
    await prefs.setString(_passwordKey, password);
    await prefs.setBool(_rememberMeKey, true);
  }

  /// Load saved credentials from SharedPreferences
  /// Returns null if no credentials are saved
  Future<Map<String, String>?> loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_rememberMeKey) ?? false;
    
    if (!rememberMe) return null;

    final email = prefs.getString(_emailKey);
    final password = prefs.getString(_passwordKey);

    if (email == null || password == null) return null;

    return {
      'email': email,
      'password': password,
    };
  }

  /// Clear saved credentials
  Future<void> clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_emailKey);
    await prefs.remove(_passwordKey);
    await prefs.remove(_rememberMeKey);
  }

  /// Check if remember me is enabled
  Future<bool> isRememberMeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberMeKey) ?? false;
  }
}
