import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/user_model.dart';
import '../../data/repos/user_repository.dart';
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
    emit(state.copyWith(isLoading: true));

    try {
      final userId = SessionService.getCurrentUserId();
      if (userId == null) {
        emit(state.copyWith(
          isLoading: false,
          error: 'No user logged in',
        ));
        return;
      }

      final userModel = await _userRepository.getUserById(userId);
      if (userModel == null) {
        emit(state.copyWith(
          isLoading: false,
          error: 'User not found',
        ));
        return;
      }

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

  Future<void> updateTheme(String theme) async {
    final userId = SessionService.getCurrentUserId();
    if (userId == null) return;

    try {
      await _userRepository.updateThemeAndLanguage(
        userId: userId,
        theme: theme,
      );
      // Reload user to get updated theme
      _loadUser();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> updateLanguage(String language) async {
    final userId = SessionService.getCurrentUserId();
    if (userId == null) return;

    try {
      await _userRepository.updateThemeAndLanguage(
        userId: userId,
        language: language,
      );
      // Reload user to get updated language
      _loadUser();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }
}

