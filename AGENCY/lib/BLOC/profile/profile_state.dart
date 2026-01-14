import '../../entities/agency_profile.dart';

class ProfileState {
  final AgencyProfile? profile;
  final bool isLoading;
  final String? error;
  final String? currentPasswordError;
  final bool isEditing;
  final bool isChangingPassword;
  final Map<String, dynamic> passwordData;

  const ProfileState({
    this.profile,
    this.isLoading = false,
    this.error,
    this.currentPasswordError,
    this.isEditing = false,
    this.isChangingPassword = false,
    this.passwordData = const {},
  });

  factory ProfileState.initial() {
    return const ProfileState(isLoading: false);
  }

  ProfileState copyWith({
    AgencyProfile? profile,
    bool? isLoading,
    String? error,
    String? currentPasswordError,
    bool? isEditing,
    bool? isChangingPassword,
    Map<String, dynamic>? passwordData,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentPasswordError: currentPasswordError,
      isEditing: isEditing ?? this.isEditing,
      isChangingPassword: isChangingPassword ?? this.isChangingPassword,
      passwordData: passwordData ?? this.passwordData,
    );
  }

  // To clear error, we might need a specific method or better copyWith logic.
  // Let's stick to simple copyWith where null means "don't change".
  // To clear error pass a specific value or just use a new state.
  // Update: To allow clearing error, let's treat it differently or just rely on recreating state or using 'null' logic if we change the signature.
  // However, simpler is to just have a specific 'clearError' helper or just set it to null in a specific way if we used a wrapper.
  // For now simple implementation:

  ProfileState copyWithNullError({
    AgencyProfile? profile,
    bool? isLoading,
    bool? isEditing,
    bool? isChangingPassword,
    Map<String, dynamic>? passwordData,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      error: null,
      currentPasswordError: null,
      isEditing: isEditing ?? this.isEditing,
      isChangingPassword: isChangingPassword ?? this.isChangingPassword,
      passwordData: passwordData ?? this.passwordData,
    );
  }
}
