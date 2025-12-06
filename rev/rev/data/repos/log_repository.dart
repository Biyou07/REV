import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/log_model.dart';

/// Log Repository - handles all log/audit trail-related database operations
class LogRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'logs';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Insert a new log entry
  Future<int> insertLog(LogModel log) async {
    final db = await _database;
    return await db.insert(_tableName, log.toMap());
  }

  /// Get log by ID
  Future<LogModel?> getLogById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return LogModel.fromMap(maps.first);
  }

  /// Get all logs
  Future<List<LogModel>> getAllLogs() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => LogModel.fromMap(map)).toList();
  }

  /// Get logs by user ID
  Future<List<LogModel>> getLogsByUserId(int userId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => LogModel.fromMap(map)).toList();
  }

  /// Get logs by entity type and ID
  Future<List<LogModel>> getLogsByEntity(
    String entityType,
    int entityId,
  ) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'entity_type = ? AND entity_id = ?',
      whereArgs: [entityType, entityId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => LogModel.fromMap(map)).toList();
  }

  /// Get logs by action
  Future<List<LogModel>> getLogsByAction(String action) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'action = ?',
      whereArgs: [action],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => LogModel.fromMap(map)).toList();
  }

  /// Delete log
  Future<int> deleteLog(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Delete old logs (before a certain date)
  Future<int> deleteLogsBefore(DateTime date) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'created_at < ?',
      whereArgs: [date.toIso8601String()],
    );
  }
}

