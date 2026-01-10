import '../repos/user_repository.dart';
import 'session_service.dart';

/// Service to manage user preferences (theme and language)
class PreferencesService {
  final UserRepository _userRepository = UserRepository();

  /// Load user preferences from database
  /// Returns a map with 'theme' and 'language' keys
  /// Returns null if no user is logged in
  Future<Map<String, String>?> loadPreferences() async {
    final userId = SessionService.getCurrentUserIdAsInt();
    if (userId == null) return null;

    final user = await _userRepository.getUserById(userId);
    if (user == null) return null;

    return {
      'theme': user.theme,
      'language': user.language,
    };
  }

  /// Save theme preference to database
  /// Returns true if successful
  Future<bool> saveTheme(String theme) async {
    final userId = SessionService.getCurrentUserIdAsInt();
    if (userId == null) return false;

    try {
      final result = await _userRepository.updateThemeAndLanguage(
        userId: userId,
        theme: theme,
      );
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  /// Save language preference to database
  /// Returns true if successful
  Future<bool> saveLanguage(String language) async {
    final userId = SessionService.getCurrentUserIdAsInt();
    if (userId == null) return false;

    try {
      final result = await _userRepository.updateThemeAndLanguage(
        userId: userId,
        language: language,
      );
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  /// Save both theme and language preferences at once
  /// Returns true if successful
  Future<bool> savePreferences({String? theme, String? language}) async {
    final userId = SessionService.getCurrentUserIdAsInt();
    if (userId == null) return false;

    try {
      final result = await _userRepository.updateThemeAndLanguage(
        userId: userId,
        theme: theme,
        language: language,
      );
      return result > 0;
    } catch (e) {
      return false;
    }
  }
}
