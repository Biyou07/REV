/// Simple session service to track current logged-in agency user
/// Stores user ID, email, and JWT token for API authentication
class SessionService {
  static String? _currentUserEmail;
  static String? _currentUserId;
  static String? _token;

  /// Set the current user email
  static void setCurrentUserEmail(String email) {
    _currentUserEmail = email;
  }

  /// Get the current user email
  static String? getCurrentUserEmail() {
    return _currentUserEmail;
  }

  /// Set the current user ID (UUID string)
  static void setCurrentUserId(String userId) {
    _currentUserId = userId;
  }

  /// Get the current user ID (UUID string)
  static String? getCurrentUserId() {
    return _currentUserId;
  }

  /// Get the current user ID as an integer (for legacy local database compatibility)
  /// Converts UUID to a stable integer hash
  static int? getCurrentUserIdAsInt() {
    if (_currentUserId == null) return null;
    // Convert UUID string to a stable integer hash
    return _currentUserId.hashCode.abs();
  }

  /// Set the authentication token
  static void setToken(String token) {
    _token = token;
  }

  /// Get the authentication token
  static String? getToken() {
    return _token;
  }

  /// Check if user is logged in
  static bool isLoggedIn() {
    return _currentUserId != null && _token != null;
  }

  /// Clear the current session
  static void clearSession() {
    _currentUserEmail = null;
    _currentUserId = null;
    _token = null;
  }
}
