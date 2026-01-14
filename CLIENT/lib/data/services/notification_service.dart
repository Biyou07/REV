import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/notification_model.dart';
import 'session_service.dart';
import '../../core/constants/constants.dart';

/// Notification Service
/// Handles all notification-related backend operations
/// Provides clean API for fetching, updating, and deleting notifications
class NotificationService {
  final String baseUrl;

  NotificationService({this.baseUrl = AppConstants.backendBaseUrl});

  /// Get authorization headers with JWT token
  Map<String, String> get _authHeaders {
    final token = SessionService.getToken();
    if (token == null) {
      throw Exception('No authentication token found. Please log in.');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Fetch all notifications for the current user
  /// GET /notifications
  /// Returns list of notifications sorted by most recent first
  /// Throws exception on error
  Future<List<NotificationModel>> fetchNotifications() async {
    try {
      final url = Uri.parse('$baseUrl/api/client/notifications');
      
      final response = await http.get(
        url,
        headers: _authHeaders,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final notificationsList = (data['notifications'] as List? ?? [])
            .map((json) => NotificationModel.fromJson(json))
            .toList();

        // Sort by most recent first
        notificationsList.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return notificationsList;
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to fetch notifications');
      }
    } catch (e) {
      if (e.toString().contains('No authentication token')) {
        rethrow;
      }
      throw Exception('Network error: Unable to fetch notifications. ${e.toString()}');
    }
  }

  /// Mark a single notification as read
  /// PATCH /notifications/:id/read
  /// Returns updated list of notifications after marking as read
  /// Throws exception on error
  Future<List<NotificationModel>> markRead(String notificationId) async {
    try {
      final url = Uri.parse('$baseUrl/api/client/notifications/$notificationId/read');
      
      final response = await http.patch(
        url,
        headers: _authHeaders,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Fetch updated notifications list
        return await fetchNotifications();
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to mark notification as read');
      }
    } catch (e) {
      if (e.toString().contains('No authentication token')) {
        rethrow;
      }
      throw Exception('Failed to mark notification as read. ${e.toString()}');
    }
  }

  /// Mark all notifications as read
  /// PATCH /notifications/mark_all_read
  /// Returns updated list of notifications after marking all as read
  /// Throws exception on error
  Future<List<NotificationModel>> markAllRead() async {
    try {
      final url = Uri.parse('$baseUrl/api/client/notifications/mark_all_read');
      
      final response = await http.patch(
        url,
        headers: _authHeaders,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Fetch updated notifications list
        return await fetchNotifications();
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to mark all notifications as read');
      }
    } catch (e) {
      if (e.toString().contains('No authentication token')) {
        rethrow;
      }
      throw Exception('Failed to mark all notifications as read. ${e.toString()}');
    }
  }

  /// Delete a single notification
  /// DELETE /notifications/:id
  /// Returns updated list of notifications after deletion
  /// Throws exception on error
  Future<List<NotificationModel>> deleteNotification(String notificationId) async {
    try {
      final url = Uri.parse('$baseUrl/api/client/notifications/$notificationId');
      
      final response = await http.delete(
        url,
        headers: _authHeaders,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Fetch updated notifications list
        return await fetchNotifications();
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to delete notification');
      }
    } catch (e) {
      if (e.toString().contains('No authentication token')) {
        rethrow;
      }
      throw Exception('Failed to delete notification. ${e.toString()}');
    }
  }

  /// Delete all notifications
  /// DELETE /notifications
  /// Returns empty list after successful deletion
  /// Throws exception on error
  Future<List<NotificationModel>> deleteAllNotifications() async {
    try {
      final url = Uri.parse('$baseUrl/api/client/notifications');
      
      final response = await http.delete(
        url,
        headers: _authHeaders,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Return empty list after deletion
        return [];
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Failed to delete all notifications');
      }
    } catch (e) {
      if (e.toString().contains('No authentication token')) {
        rethrow;
      }
      throw Exception('Failed to delete all notifications. ${e.toString()}');
    }
  }

  /// Get count of unread notifications
  /// Fetches notifications and counts unread ones
  /// Returns 0 if error occurs
  Future<int> getUnreadCount() async {
    try {
      final notifications = await fetchNotifications();
      return notifications.where((n) => !n.isRead).length;
    } catch (e) {
      // Return 0 on error to avoid breaking badge display
      return 0;
    }
  }
}
