import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileState.initial()) {
    // Load current user (in a real app, this would fetch from storage/API)
    _loadUser();
  }

  void _loadUser() {
    // Simulate loading user data
    // In a real app, this would fetch from SharedPreferences, secure storage, or API
    emit(state.copyWith(
      isLoading: true,
    ));

    // Simulate API call
    Future.delayed(const Duration(milliseconds: 500), () {
      // Mock user data matching login credentials
      // Login: test@example.com / 123456
      final mockUser = User(
        id: '1',
        name: 'Test User',
        email: 'test@example.com',
      );

      emit(state.copyWith(
        user: mockUser,
        isLoading: false,
      ));
    });
  }

  void updatePasswordData(String field, String value) {
    final newPasswordData = Map<String, dynamic>.from(state.passwordData);
    newPasswordData[field] = value;
    emit(state.copyWith(passwordData: newPasswordData));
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
      final updatedUser = state.user!.copyWith(name: newName);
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
      emit(state.copyWith(error: 'New passwords do not match'));
      return false;
    }

    if (newPassword.length < 6) {
      emit(state.copyWith(error: 'Password must be at least 6 characters'));
      return false;
    }

    emit(state.copyWith(
      isLoading: true,
      error: null,
    ));

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));

    // In a real app, verify current password and update via API
    emit(state.copyWith(
      isLoading: false,
      isChangingPassword: false,
      passwordData: {},
    ));

    return true;
  }

  void logout() {
    emit(ProfileState.initial());
  }

  void clearError() {
    emit(state.copyWith(error: null));
  }
}

