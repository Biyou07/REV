import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/agency_repository.dart';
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

  void toggleEdit() {
    emit(state.copyWith(isEditing: !state.isEditing));
  }

  Future<void> updateProfile(AgencyProfile updatedProfile) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final profile = await _repository.updateAgencyProfile(updatedProfile);

      emit(
        state.copyWith(
          isLoading: false,
          profile: profile,
          isEditing: false,
          error: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  void toggleChangePassword() {
    emit(state.copyWith(isChangingPassword: !state.isChangingPassword));
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      emit(
        state.copyWith(
          isLoading: false,
          isChangingPassword: false,
          error: null,
          passwordData: {'success': true},
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          error: e.toString(),
          passwordData: {'success': false},
        ),
      );
    }
  }
}
