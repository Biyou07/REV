import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/notifications/notifications_repository.dart';
import 'notifications_state.dart';

/// Notifications Cubit
/// Manages notifications state and operations
class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository _repository;

  NotificationsCubit({
    required NotificationsRepository repository,
  })  : _repository = repository,
        super(NotificationsState.initial()) {
    // Load notifications on initialization
    loadNotifications();
  }

  /// Load all notifications from backend
  Future<void> loadNotifications() async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final notifications = await _repository.getNotifications();
      emit(state.copyWith(
        notifications: notifications,
        isLoading: false,
        error: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId) async {
    // Optimistically update UI
    final updatedNotifications = state.notifications.map((notification) {
      if (notification.id == notificationId) {
        return notification.copyWith(isRead: true);
      }
      return notification;
    }).toList();

    emit(state.copyWith(
      notifications: updatedNotifications,
      isMarkingAsRead: true,
    ));

    try {
      await _repository.markAsRead(notificationId);
      emit(state.copyWith(isMarkingAsRead: false));
    } catch (e) {
      // Revert on error
      emit(state.copyWith(
        notifications: state.notifications,
        isMarkingAsRead: false,
        error: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final unreadNotifications =
        state.notifications.where((n) => !n.isRead).toList();

    if (unreadNotifications.isEmpty) return;

    // Optimistically update UI
    final updatedNotifications = state.notifications.map((notification) {
      return notification.copyWith(isRead: true);
    }).toList();

    emit(state.copyWith(
      notifications: updatedNotifications,
      isMarkingAsRead: true,
    ));

    try {
      // Use the backend's mark all read endpoint
      await _repository.markAllRead();
      // Reload notifications to get updated state from backend
      await loadNotifications();
      emit(state.copyWith(isMarkingAsRead: false));
    } catch (e) {
      // Revert on error
      emit(state.copyWith(
        notifications: state.notifications,
        isMarkingAsRead: false,
        error: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  /// Delete a single notification
  Future<void> deleteNotification(String notificationId) async {
    // Optimistically update UI
    final updatedNotifications = state.notifications
        .where((notification) => notification.id != notificationId)
        .toList();

    emit(state.copyWith(
      notifications: updatedNotifications,
      isDeleting: true,
    ));

    try {
      await _repository.deleteNotification(notificationId);
      emit(state.copyWith(isDeleting: false));
    } catch (e) {
      // Revert on error
      emit(state.copyWith(
        notifications: state.notifications,
        isDeleting: false,
        error: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  /// Delete all notifications
  Future<void> deleteAllNotifications() async {
    emit(state.copyWith(isDeleting: true));

    try {
      await _repository.deleteAllNotifications();
      emit(state.copyWith(
        notifications: [],
        isDeleting: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isDeleting: false,
        error: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }
}
