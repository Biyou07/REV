import 'dart:async';
import 'dart:io' show Platform;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'session_service.dart';
import '../../core/constants/constants.dart';
import '../../Bloc/notifications_state/notifications_cubit.dart';

/// Android-only FCM Notification Service
/// All iOS APNs-related calls have been removed/disabled.
class FcmNotificationService {
  // Lazily created singleton
  static FcmNotificationService? _instance;
  factory FcmNotificationService() =>
      _instance ??= FcmNotificationService._internal();
  FcmNotificationService._internal();

  FirebaseMessaging? _firebaseMessaging;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;

  String get baseUrl => AppConstants.backendBaseUrl;
  String? get fcmToken => _fcmToken;

  /// Initialize FCM and local notifications (Android only)
  Future<void> initialize() async {
    print('🔔 FCM: Initializing (Android-only)');

    try {
      if (!Platform.isAndroid) {
        print('ℹ️ FCM: Push disabled on non-Android platform.');
        return;
      }

      _firebaseMessaging ??= FirebaseMessaging.instance;

      await _initializeLocalNotifications();
      _setupMessageHandlers();
      await _getFcmToken();

      print('✅ FCM: Initialization complete (Android)');
    } catch (e, s) {
      print('❌ FCM: Initialization error - $e');
      print(s);
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped);

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'rev_notifications',
      'REV Notifications',
      description: 'Notifications for rental updates and reminders',
      importance: Importance.high,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    print('✅ FCM: Local notifications initialized (Android)');
  }

  /// APNs-related functions intentionally removed. No-op placeholder kept for safety.
  Future<void> forceApnsRegistration() async {
    print('ℹ️ FCM: forceApnsRegistration is disabled (APNs removed)');
  }

  Future<void> _getFcmToken() async {
    try {
      if (_firebaseMessaging == null) return;
      if (!Platform.isAndroid) return;

      _fcmToken = await _firebaseMessaging!.getToken();
      if (_fcmToken == null) {
        print('⚠️ FCM: No token available');
        return;
      }

      print('🔔 FCM: Token received: ${_fcmToken!.substring(0, 20)}...');

      print('🔔 FCM: Using token, sending to backend...');
      await _sendTokenToBackend(_fcmToken!);
    } catch (e, stackTrace) {
      print('❌ FCM: Error in onUserLogin: $e');
      print('   Stack trace: $stackTrace');

      // On iOS, if APNs error, the listener will handle retry
      if (Platform.isIOS && e.toString().contains('apns-token-not-set')) {
        print('ℹ️ FCM: APNs not ready - listener will retry automatically');
      }
    }
  }

  /// Allow the app to provide a NotificationsCubit so the service can refresh
  /// notifications when appropriate (e.g., after login or token update).
  NotificationsCubit? _notificationsCubit;

  void setNotificationsCubit(NotificationsCubit cubit) {
    _notificationsCubit = cubit;
  }

  /// Called after a successful user login/signup to ensure token is refreshed
  /// and notifications are loaded from backend.
  Future<void> onUserLogin() async {
    await _getFcmToken();
    try {
      await _notificationsCubit?.loadNotifications();
    } catch (e) {
      print('⚠️ FCM: Failed to load notifications after login: $e');
    }
  }

  void _setupMessageHandlers() {
    if (_firebaseMessaging == null) return;

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      final notification = message.notification;
      final title = notification?.title ?? 'REV Notification';
      final body = notification?.body ?? '';

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'rev_notifications',
        'REV Notifications',
        channelDescription: 'Notifications for rental updates and reminders',
        importance: Importance.high,
        priority: Priority.high,
      );

      final NotificationDetails platformDetails =
          NotificationDetails(android: androidDetails);

      await _localNotifications.show(
        message.hashCode,
        title,
        body,
        platformDetails,
        payload: message.data.isNotEmpty ? jsonEncode(message.data) : null,
      );
    });

    // When the user taps a notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('🔔 FCM: Notification opened: ${message.messageId}');
    });

    // Handle token refresh
    _firebaseMessaging!.onTokenRefresh.listen((token) async {
      _fcmToken = token;
      print('🔁 FCM: Token refreshed: ${token.substring(0, 20)}...');
      await _sendTokenToBackend(token);
    });
  }

  void _onNotificationTapped(NotificationResponse response) async {
    final payload = response.payload;
    if (payload != null && payload.isNotEmpty) {
      print('🔔 FCM: Local notification tapped, payload: $payload');
    }
  }

  Future<void> _sendTokenToBackend(String token) async {
    try {
      final uri = Uri.parse('$baseUrl/api/client/users/fcm-token');
      final headers = <String, String>{'Content-Type': 'application/json'};
      final sessionToken = SessionService.getToken();
      if (sessionToken != null) {
        headers['Authorization'] = 'Bearer $sessionToken';
      }

      final body = jsonEncode({'token': token});
      final resp = await http
          .post(uri, headers: headers, body: body)
          .timeout(const Duration(seconds: 10));

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        print('✅ FCM: Token posted to backend');
      } else {
        print('⚠️ FCM: Failed posting token, status: ${resp.statusCode}');
      }
    } catch (e) {
      print('❌ FCM: Error sending token to backend: $e');
    }
  }

  /// Get current notification permission status
  Future<AuthorizationStatus> getPermissionStatus() async {
    if (_firebaseMessaging == null) {
      return AuthorizationStatus.notDetermined;
    }

    final settings = await _firebaseMessaging!.getNotificationSettings();
    return settings.authorizationStatus;
  }

  /// Clear FCM token when user logs out
  Future<void> onUserLogout() async {
    // Token will be cleared on backend when user logs out
    _fcmToken = null;
  }
}
