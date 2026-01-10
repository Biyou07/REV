/// User Repository Interface
/// Defines the contract for user authentication operations
/// This abstraction allows for easy testing and different implementations (API, local DB, mock)
abstract class UserRepository {
  /// Sign up a new user
  /// Sends user data to backend API and returns the created user ID
  /// Throws an exception if signup fails (email exists, validation error, network error)
  Future<String> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
    String? licenseNumber,
  });

  /// Login user with email and password
  /// Returns user ID on success, throws exception on failure
  Future<String> login({
    required String email,
    required String password,
  });

  /// Check if email already exists in the system
  /// Used for validation before signup
  Future<bool> emailExists(String email);

  /// Get user profile by ID
  /// Returns user data or null if not found
  Future<Map<String, dynamic>?> getUserById(String userId);

  /// Update user profile
  Future<void> updateUser({
    required String userId,
    String? firstName,
    String? lastName,
    String? phone,
    String? licenseNumber,
  });

  /// Update user profile and return success/failure
  /// Returns true on success
  Future<bool> updateUserProfile({
    required String userId,
    required String firstName,
    required String lastName,
    required String phone,
    required String licenseNumber,
  });

  /// Change user password
  /// Verifies current password and updates to new password
  /// Returns true on success, throws exception on failure
  Future<bool> changePassword({
    required String userId,
    required String currentPassword,
    required String newPassword,
  });
}
