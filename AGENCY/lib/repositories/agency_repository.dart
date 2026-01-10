import '../entities/agency_profile.dart';

/// Abstract base class for Agency Repository
abstract class AgencyRepository {
  /// Factory constructor to return the appropriate implementation.
  /// Currently returns [MockAgencyRepository].
  /// Change this to return a real implementation (e.g., SupabaseAgencyRepository) later.
  factory AgencyRepository() {
    return MockAgencyRepository();
  }

  Future<AgencyProfile> getAgencyProfile();
  Future<void> updateAgencyProfile(AgencyProfile profile);
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

/// Mock implementation of Agency Repository
class MockAgencyRepository implements AgencyRepository {
  // Singleton pattern to keep data in memory during session
  static final MockAgencyRepository _instance = MockAgencyRepository._internal();

  factory MockAgencyRepository() {
    return _instance;
  }

  MockAgencyRepository._internal();

  // Mock data
  AgencyProfile _currentProfile = AgencyProfile(
    id: 'agency-123',
    name: 'Luxury Car Rentals',
    email: 'info@luxuryrentals.com',
    phone: '+213 555 123 456',
    address: '123 Didouche Mourad St, Algiers',
    averageRating: 4.8,
    reviewsCount: 156,
    imageUrl: 'https://images.unsplash.com/photo-1560250097-0b93528c311a?w=400',
    licenseNumber: 'AG-2024-001',
  );

  @override
  Future<AgencyProfile> getAgencyProfile() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    return _currentProfile;
  }

  @override
  Future<void> updateAgencyProfile(AgencyProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    _currentProfile = profile;
    // In a real app, we would send the update to the backend here
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    // Simulate simple validation
    if (newPassword.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }
    // Success
  }
}
