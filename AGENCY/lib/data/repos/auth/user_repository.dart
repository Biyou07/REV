/// User Repository Interface
/// Defines the contract for user authentication operations
abstract class UserRepository {
  /// Sign up a new agency user
  Future<String> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String agencyName,
    String? phone,
    String? address,
  });

  /// Login an existing user
  Future<String> login({required String email, required String password});
}
