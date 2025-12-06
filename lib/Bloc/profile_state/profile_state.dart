import '../../domain/entities/user.dart';

class ProfileState {
  final User? user;
  final bool isLoading;
  final String? error;
  final bool isEditing;
  final bool isChangingPassword;
  final Map<String, dynamic> passwordData;

  const ProfileState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isEditing = false,
    this.isChangingPassword = false,
    this.passwordData = const {},
  });

  ProfileState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool? isEditing,
    bool? isChangingPassword,
    Map<String, dynamic>? passwordData,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isEditing: isEditing ?? this.isEditing,
      isChangingPassword: isChangingPassword ?? this.isChangingPassword,
      passwordData: passwordData ?? this.passwordData,
    );
  }

  String get currentPassword => passwordData['currentPassword'] ?? '';
  String get newPassword => passwordData['newPassword'] ?? '';
  String get confirmPassword => passwordData['confirmPassword'] ?? '';

  factory ProfileState.initial() {
    return const ProfileState(
      isLoading: false,
      isEditing: false,
      isChangingPassword: false,
      passwordData: {},
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProfileState &&
        other.user?.id == user?.id &&
        other.isLoading == isLoading &&
        other.error == error &&
        other.isEditing == isEditing &&
        other.isChangingPassword == isChangingPassword;
  }

  @override
  int get hashCode =>
      (user?.id.hashCode ?? 0) ^
      isLoading.hashCode ^
      error.hashCode ^
      isEditing.hashCode ^
      isChangingPassword.hashCode;
}

