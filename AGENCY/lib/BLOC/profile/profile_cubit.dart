import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/agency/agency_repository.dart';
import '../../entities/agency_profile.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final AgencyRepository _repository;

  ProfileCubit(this._repository) : super(ProfileState.initial()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final profile = await _repository.getAgencyProfile();
      emit(
        state.copyWith(
          isLoading: false,
          profile: profile,
          error: null, // Clear error on success
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  void startEditing() {
    emit(state.copyWith(isEditing: true));
  }

  void cancelEditing() {
    emit(state.copyWith(isEditing: false));
  }

  Future<void> updateProfile({
    String? firstName,
    String? lastName,
    String? agencyName,
    String? email,
    String? phone,
    String? address,
  }) async {
    if (state.profile == null) return;

    emit(state.copyWith(isLoading: true, error: null));

    try {
      final updatedProfile = state.profile!.copyWith(
        firstName: firstName,
        lastName: lastName,
        agencyName: agencyName,
        email: email,
        phone: phone,
        address: address,
      );

      final profile = await _repository.updateAgencyProfile(updatedProfile);

      emit(
        state.copyWith(
          isLoading: false,
          profile: profile,
          isEditing: false,
          error: 'Profile updated successfully!',
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  void toggleChangePassword() {
    emit(state.copyWith(isChangingPassword: !state.isChangingPassword));
  }

  void startChangingPassword() {
    emit(state.copyWith(isChangingPassword: true));
  }

  void cancelChangingPassword() {
    emit(state.copyWith(isChangingPassword: false));
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (newPassword != confirmPassword) {
      emit(
        state.copyWith(
          error: "Passwords do not match",
          currentPasswordError: null,
        ),
      );
      return false;
    }

    if (newPassword.length < 6) {
      emit(
        state.copyWith(
          error: 'Password must be at least 6 characters',
          currentPasswordError: null,
        ),
      );
      return false;
    }

    emit(
      state.copyWith(isLoading: true, error: null, currentPasswordError: null),
    );

    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      emit(
        state.copyWith(
          isLoading: false,
          isChangingPassword: false,
          passwordData: {'success': true},
          error: null,
          currentPasswordError: null,
        ),
      );
      return true;
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      emit(
        state.copyWith(
          isLoading: false,
          error: errorMessage,
          currentPasswordError: errorMessage,
        ),
      );
      return false;
    }
  }

  void clearError() {
    emit(state.copyWith(error: null, currentPasswordError: null));
  }
}
