import '../../entities/agency_profile.dart';

class ProfileState {
  final AgencyProfile? profile;
  final bool isLoading;
  final String? error;
  final bool isEditing;
  final bool isChangingPassword;
  final Map<String, dynamic> passwordData;

  const ProfileState({
    this.profile,
    this.isLoading = false,
    this.error,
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
    bool? isEditing,
    bool? isChangingPassword,
    Map<String, dynamic>? passwordData,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isLoading: isLoading ?? this.isLoading,
      error: error, // If passed as null (default), implies clearing error if not explicitly handled? No, usually typical copyWith keeps old unless overwritten. But for error usually we might want to clear it. Let's follow standard pattern: if argument is null, keep old. To clear, we need to handle it in logic or make checking explicitly.
      // Actually standard copyWith: if null, keep old.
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
      isEditing: isEditing ?? this.isEditing,
      isChangingPassword: isChangingPassword ?? this.isChangingPassword,
      passwordData: passwordData ?? this.passwordData,
    );
  }
}
