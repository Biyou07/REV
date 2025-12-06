import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/notification_model.dart';

/// Notification Repository - handles all notification-related database operations
class NotificationRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'notifications';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Insert a new notification
  Future<int> insertNotification(NotificationModel notification) async {
    final db = await _database;
    return await db.insert(_tableName, notification.toMap());
  }

  /// Get notification by ID
  Future<NotificationModel?> getNotificationById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return NotificationModel.fromMap(maps.first);
  }

  /// Get all notifications for a user
  Future<List<NotificationModel>> getNotificationsByUserId(int userId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  /// Get unread notifications for a user
  Future<List<NotificationModel>> getUnreadNotificationsByUserId(
    int userId,
  ) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'user_id = ? AND is_read = ?',
      whereArgs: [userId, 0],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => NotificationModel.fromMap(map)).toList();
  }

  /// Mark notification as read
  Future<int> markAsRead(int id) async {
    final db = await _database;
    return await db.update(
      _tableName,
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Mark all notifications as read for a user
  Future<int> markAllAsRead(int userId) async {
    final db = await _database;
    return await db.update(
      _tableName,
      {'is_read': 1},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  /// Delete notification
  Future<int> deleteNotification(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete all notifications for a user
  Future<int> deleteNotificationsByUserId(int userId) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}

