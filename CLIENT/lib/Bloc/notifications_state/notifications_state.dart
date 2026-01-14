import '../../data/models/notification_model.dart';

/// Notifications State
/// Manages the state of notifications in the app
class NotificationsState {
  final List<NotificationModel> notifications;
  final bool isLoading;
  final String? error;
  final bool isMarkingAsRead;
  final bool isDeleting;

  const NotificationsState({
    required this.notifications,
    this.isLoading = false,
    this.error,
    this.isMarkingAsRead = false,
    this.isDeleting = false,
  });

  /// Initial state
  factory NotificationsState.initial() {
    return const NotificationsState(
      notifications: [],
      isLoading: false,
      error: null,
      isMarkingAsRead: false,
      isDeleting: false,
    );
  }

  /// Copy with method
  NotificationsState copyWith({
    List<NotificationModel>? notifications,
    bool? isLoading,
    String? error,
    bool? isMarkingAsRead,
    bool? isDeleting,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isMarkingAsRead: isMarkingAsRead ?? this.isMarkingAsRead,
      isDeleting: isDeleting ?? this.isDeleting,
    );
  }

  /// Get unread notifications count
  int get unreadCount {
    return notifications.where((n) => !n.isRead).length;
  }

  /// Check if there are any notifications
  bool get hasNotifications => notifications.isNotEmpty;

  /// Check if there are unread notifications
  bool get hasUnreadNotifications => unreadCount > 0;
}
