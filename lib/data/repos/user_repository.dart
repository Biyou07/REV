import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/user_model.dart';

/// User Repository - handles all user-related database operations
class UserRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'users';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Insert a new user
  Future<int> insertUser(UserModel user) async {
    final db = await _database;
    return await db.insert(_tableName, user.toMap());
  }

  /// Get user by ID
  Future<UserModel?> getUserById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Get user by email
  Future<UserModel?> getUserByEmail(String email) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'email = ?',
      whereArgs: [email],
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Get all users
  Future<List<UserModel>> getAllUsers() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(_tableName);
    return maps.map((map) => UserModel.fromMap(map)).toList();
  }

  /// Update user
  Future<int> updateUser(UserModel user) async {
    final db = await _database;
    return await db.update(
      _tableName,
      user.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  /// Delete user
  Future<int> deleteUser(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Check if email exists
  Future<bool> emailExists(String email) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'email = ?',
      whereArgs: [email],
    );
    return maps.isNotEmpty;
  }
}

