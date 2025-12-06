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
}