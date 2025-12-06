import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/user_model.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

/// User Repository - simplified version
class UserRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'users';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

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

  /// Create a new user with email, firstName, password, optional theme and language
  /// Throws an exception if email already exists
  Future<int> createUser({
    required String firstName,
    required String email,
    required String password,
    String theme = 'Dark',
    String language = 'en',
  }) async {
    final db = await _database;

    if (await emailExists(email)) {
      throw Exception('Email already exists');
    }

    final hashedPassword = sha256.convert(utf8.encode(password)).toString();

    final user = UserModel(
      firstName: firstName,
      email: email,
      passwordHash: hashedPassword,
    );

    return await db.insert(_tableName, user.toMap());
  }

  Future<UserModel?> login({
  required String email,
  required String password,
}) async {
  final db = await _database;

  // Hash the password using sha256
  final hashedPassword = sha256.convert(utf8.encode(password)).toString();

  // Query the database
  final List<Map<String, dynamic>> maps = await db.query(
    _tableName,
    where: 'email = ? AND password_hash = ?',
    whereArgs: [email, hashedPassword],
  );

  if (maps.isEmpty) return null;

  return UserModel.fromMap(maps.first);
}

  /// Get user by ID
  Future<UserModel?> getUserById(int userId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (maps.isEmpty) return null;
    return UserModel.fromMap(maps.first);
  }

  /// Update user theme and language
  Future<int> updateThemeAndLanguage({
    required int userId,
    String? theme,
    String? language,
  }) async {
    final db = await _database;

    final Map<String, dynamic> updates = {};
    if (theme != null) updates['theme'] = theme;
    if (language != null) updates['language'] = language;

    if (updates.isEmpty) return 0;

    return await db.update(
      _tableName,
      updates,
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  /// Change user password
  /// Verifies current password and updates to new password
  /// Throws exception if current password is incorrect
  Future<bool> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final db = await _database;

    // Get current user to verify password
    final user = await getUserById(userId);
    if (user == null) {
      throw Exception('User not found');
    }

    // Hash the current password to verify
    final currentPasswordHash = sha256.convert(utf8.encode(currentPassword)).toString();

    // Verify current password matches
    if (user.passwordHash != currentPasswordHash) {
      throw Exception('Current password is incorrect');
    }

    // Hash the new password
    final newPasswordHash = sha256.convert(utf8.encode(newPassword)).toString();

    // Update password in database
    final result = await db.update(
      _tableName,
      {'password_hash': newPasswordHash},
      where: 'id = ?',
      whereArgs: [userId],
    );

    return result > 0;
  }
}