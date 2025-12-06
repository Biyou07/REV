/// Simple session service to track current logged-in user
class SessionService {
  static String? _currentUserEmail;

  /// Set the current user email
  static void setCurrentUserEmail(String email) {
    _currentUserEmail = email;
  }

  /// Get the current user email
  static String? getCurrentUserEmail() {
    return _currentUserEmail;
  }

  /// Clear the current session
  static void clearSession() {
    _currentUserEmail = null;
  }
}

