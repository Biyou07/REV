import '../../models/notification_model.dart';

/// Notifications Repository Interface
/// Defines contract for managing notification operations
abstract class NotificationsRepository {
  /// Fetch all notifications for the current user
  Future<List<NotificationModel>> getNotifications();

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId);

  /// Delete a single notification
  Future<void> deleteNotification(String notificationId);

  /// Delete all notifications
  Future<void> deleteAllNotifications();

  /// Mark all notifications as read
  Future<void> markAllRead();
}
