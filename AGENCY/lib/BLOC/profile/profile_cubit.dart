import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/agency_repository.dart';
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
      emit(state.copyWith(
        isLoading: false,
        profile: profile,
        error: null, // Clear error on success
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  void startEditing() {
    emit(state.copyWith(isEditing: true));
  }

  void cancelEditing() {
    emit(state.copyWith(isEditing: false));
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    if (state.profile == null) return;

    emit(state.copyWith(isLoading: true, error: null));

    try {
      final updatedProfile = state.profile!.copyWith(
        name: name,
        phone: phone,
        address: address,
      );

      await _repository.updateAgencyProfile(updatedProfile);

      emit(state.copyWith(
        isLoading: false,
        profile: updatedProfile,
        isEditing: false,
        error: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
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
      emit(state.copyWith(error: "Passwords do not match"));
      return false;
    }

    emit(state.copyWith(isLoading: true, error: null));

    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      emit(state.copyWith(
        isLoading: false,
        isChangingPassword: false,
        error: null,
      ));
      return true;
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
      return false;
    }
  }
}
