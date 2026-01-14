import '../../../entities/agency_profile.dart';
import '../../../core/constants.dart';
import 'agency_repository_impl.dart';

/// Agency Repository Interface
/// Defines contract for managing agency profile operations
abstract class AgencyRepository {
  /// Factory constructor to return the appropriate implementation.
  factory AgencyRepository() {
    return AgencyRepositoryImpl(baseUrl: AppConstants.backendBaseUrl);
  }

  Future<AgencyProfile> getAgencyProfile();
  Future<AgencyProfile> updateAgencyProfile(AgencyProfile profile);
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
