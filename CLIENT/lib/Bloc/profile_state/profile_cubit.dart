import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/user_model.dart';
import '../../data/repos/auth/user_repository.dart';
import '../../data/services/session_service.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final UserRepository _userRepository;

  ProfileCubit(this._userRepository) : super(ProfileState.initial()) {
    _loadUser();
  }

  /// Public method to reload user data (useful after login)
  void loadUser() {
    _loadUser();
  }

  void _loadUser() async {
    print('🔄 PROFILE: Loading user data...');
    emit(state.copyWith(isLoading: true));

    try {
      final userId = SessionService.getCurrentUserId();
      if (userId == null) {
        print('❌ PROFILE: No user logged in');
        emit(state.copyWith(
          isLoading: false,
          error: 'No user logged in',
        ));
        return;
      }

      print('📞 PROFILE: Fetching user data for ID: $userId');
      final userData = await _userRepository.getUserById(userId);
      if (userData == null) {
        print('❌ PROFILE: User not found');
        emit(state.copyWith(
          isLoading: false,
          error: 'User not found',
        ));
        return;
      }

      print('✅ PROFILE: User data received: ${userData['email']}');

      // Convert backend response to UserModel format
      // Backend has: {first_name, last_name, phone, license_number, ...}
      // UserModel expects: {firstName, lastName, phone, licenseNumber, ...}
      final userModel = UserModel(
        id: userData['id']
            ?.hashCode
            .abs(), // Convert UUID to int hash for legacy compatibility
        firstName: userData['first_name'] ?? '',
        lastName: userData['last_name'] ?? '',
        email: userData['email'] ?? '',
        phone: userData['phone'] as String?,
        licenseNumber: userData['license_number'] as String?,
        theme: 'Dark', // Default theme, should come from preferences
        language: 'en', // Default language, should come from preferences
        passwordHash: '', // Not needed for display
      );

      emit(state.copyWith(
        user: userModel,
        isLoading: false,
        error: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  void updatePasswordData(String field, String value) {
    final newPasswordData = Map<String, dynamic>.from(state.passwordData);
    newPasswordData[field] = value;
    emit(state.copyWith(
      passwordData: newPasswordData,
      currentPasswordError: null,
    ));
  }

  void startEditing() {
    emit(state.copyWith(isEditing: true));
  }

  void cancelEditing() {
    emit(state.copyWith(isEditing: false));
  }

  void updateName(String newName) {
    if (state.user == null) return;

    emit(state.copyWith(
      isLoading: true,
    ));

    // Simulate API call
    Future.delayed(const Duration(milliseconds: 500), () {
      final updatedUser = state.user!.copyWith(firstName: newName);
      emit(state.copyWith(
        user: updatedUser,
        isLoading: false,
        isEditing: false,
      ));
    });
  }

  /// Update user profile with all fields
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    required String licenseNumber,
  }) async {
    if (state.user == null) return false;

    emit(state.copyWith(isLoading: true));

    try {
      final userId = SessionService.getCurrentUserId();
      if (userId == null) {
        emit(state.copyWith(
          isLoading: false,
          error: 'No user logged in',
        ));
        return false;
      }

      // Call repository to update user
      final success = await _userRepository.updateUserProfile(
        userId: userId,
        firstName: firstName,
        lastName: lastName,
        phone: phone,
        licenseNumber: licenseNumber,
      );

      if (success) {
        // Update local state with new data
        final updatedUser = state.user!.copyWith(
          firstName: firstName,
          lastName: lastName,
          phone: phone,
          licenseNumber: licenseNumber,
        );

        emit(state.copyWith(
          user: updatedUser,
          isLoading: false,
          isEditing: false,
          error: null,
        ));
        return true;
      } else {
        emit(state.copyWith(
          isLoading: false,
          error: 'Failed to update profile',
        ));
        return false;
      }
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
      return false;
    }
  }

  void startChangingPassword() {
    emit(state.copyWith(
      isChangingPassword: true,
      passwordData: {},
    ));
  }

  void cancelChangingPassword() {
    emit(state.copyWith(
      isChangingPassword: false,
      passwordData: {},
    ));
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (newPassword != confirmPassword) {
      emit(state.copyWith(
        error: 'New passwords do not match',
        currentPasswordError: null,
      ));
      return false;
    }

    if (newPassword.length < 6) {
      emit(state.copyWith(
        error: 'Password must be at least 6 characters',
        currentPasswordError: null,
      ));
      return false;
    }

    final userId = SessionService.getCurrentUserId();
    if (userId == null) {
      emit(state.copyWith(
        error: 'No user logged in',
        currentPasswordError: null,
      ));
      return false;
    }

    emit(state.copyWith(
      isLoading: true,
      error: null,
      currentPasswordError: null,
    ));

    try {
      final success = await _userRepository.changePassword(
        userId: userId,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (success) {
        emit(state.copyWith(
          isLoading: false,
          isChangingPassword: false,
          passwordData: {},
          error: null,
          currentPasswordError: null,
        ));
        return true;
      } else {
        emit(state.copyWith(
          isLoading: false,
          error: 'Failed to change password',
          currentPasswordError: null,
        ));
        return false;
      }
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      emit(state.copyWith(
        isLoading: false,
        error: errorMessage,
        currentPasswordError: errorMessage,
        // Don't close the change password section on error
      ));
      return false;
    }
  }

  void logout() {
    SessionService.clearSession();
    emit(ProfileState.initial());
  }

  void clearError() {
    emit(state.copyWith(
      error: null,
      currentPasswordError: null,
    ));
  }
}
