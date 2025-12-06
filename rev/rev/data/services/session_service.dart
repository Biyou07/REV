/// Simple session service to track current logged-in user
class SessionService {
  static String? _currentUserEmail;
  static int? _currentUserId;

  /// Set the current user email
  static void setCurrentUserEmail(String email) {
    _currentUserEmail = email;
  }

  /// Get the current user email
  static String? getCurrentUserEmail() {
    return _currentUserEmail;
  }

  /// Set the current user ID
  static void setCurrentUserId(int userId) {
    _currentUserId = userId;
  }

  /// Get the current user ID
  static int? getCurrentUserId() {
    return _currentUserId;
  }

  /// Clear the current session
  static void clearSession() {
    _currentUserEmail = null;
    _currentUserId = null;
  }
}

