import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../services/session_service.dart';
import '../../models/notification_model.dart';
import 'notifications_repository.dart';

/// Notifications Repository Implementation
/// Handles all API communication with the backend for notification operations
class NotificationsRepositoryImpl implements NotificationsRepository {
  final String baseUrl;
  final SessionService sessionService;

  NotificationsRepositoryImpl({
    required this.baseUrl,
    required this.sessionService,
  });

  /// Get authorization header with JWT token
  Map<String, String> get _authHeaders {
    final token = SessionService.getToken();
    if (token == null) {
      throw Exception('No authentication token found');
    }
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  @override
  Future<List<NotificationModel>> getNotifications() async {
    print('\n═══════════════════════════════════════');
    print('🔔 NOTIFICATIONS: GET ALL');
    print('═══════════════════════════════════════');

    try {
      final url = Uri.parse('$baseUrl/api/client/notifications');
      print('🌐 Request URL: $url');

      final response = await http.get(
        url,
        headers: _authHeaders,
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final notificationsList = (data['notifications'] as List? ?? [])
            .map((json) => NotificationModel.fromJson(json))
            .toList();

        // Sort by most recent first
        notificationsList.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        print('✅ SUCCESS: Loaded ${notificationsList.length} notifications');
        print('═══════════════════════════════════════\n');
        return notificationsList;
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to load notifications');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    print('\n═══════════════════════════════════════');
    print('🔔 NOTIFICATIONS: MARK AS READ');
    print('═══════════════════════════════════════');
    print('🆔 Notification ID: $notificationId');

    try {
      final url =
          Uri.parse('$baseUrl/api/client/notifications/$notificationId/read');
      print('🌐 Request URL: $url');

      final response = await http.patch(
        url,
        headers: _authHeaders,
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ SUCCESS: Notification marked as read');
        print('═══════════════════════════════════════\n');
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(
            error['message'] ?? 'Failed to mark notification as read');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    print('\n═══════════════════════════════════════');
    print('🔔 NOTIFICATIONS: DELETE');
    print('═══════════════════════════════════════');
    print('🆔 Notification ID: $notificationId');

    try {
      final url =
          Uri.parse('$baseUrl/api/client/notifications/$notificationId');
      print('🌐 Request URL: $url');

      final response = await http.delete(
        url,
        headers: _authHeaders,
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ SUCCESS: Notification deleted');
        print('═══════════════════════════════════════\n');
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(error['message'] ?? 'Failed to delete notification');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<void> deleteAllNotifications() async {
    print('\n═══════════════════════════════════════');
    print('🔔 NOTIFICATIONS: DELETE ALL');
    print('═══════════════════════════════════════');

    try {
      final url = Uri.parse('$baseUrl/api/client/notifications');
      print('🌐 Request URL: $url');

      final response = await http.delete(
        url,
        headers: _authHeaders,
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ SUCCESS: All notifications deleted');
        print('═══════════════════════════════════════\n');
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(
            error['message'] ?? 'Failed to delete all notifications');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }

  @override
  Future<void> markAllRead() async {
    print('\n═══════════════════════════════════════');
    print('🔔 NOTIFICATIONS: MARK ALL AS READ');
    print('═══════════════════════════════════════');

    try {
      final url = Uri.parse('$baseUrl/api/client/notifications/mark_all_read');
      print('🌐 Request URL: $url');

      final response = await http.patch(
        url,
        headers: _authHeaders,
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ SUCCESS: All notifications marked as read');
        print('═══════════════════════════════════════\n');
      } else {
        final error = jsonDecode(response.body);
        print('❌ ERROR: ${error['message']}');
        print('═══════════════════════════════════════\n');
        throw Exception(
            error['message'] ?? 'Failed to mark all notifications as read');
      }
    } catch (e) {
      print('❌ EXCEPTION: $e');
      print('═══════════════════════════════════════\n');
      rethrow;
    }
  }
}
