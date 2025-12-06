import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/car_model.dart';
import 'dart:convert';

/// Favorites Repository - handles favorite cars database operations
class FavoritesRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'favorits'; // Note: table has typo in schema

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Add a car to user's favorites
  Future<void> addFavorite(int userId, int carId) async {
    final db = await _database;
    await db.insert(
      _tableName,
      {
        'user_id': userId,
        'car_id': carId,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Remove a car from user's favorites
  Future<void> removeFavorite(int userId, int carId) async {
    final db = await _database;
    await db.delete(
      _tableName,
      where: 'user_id = ? AND car_id = ?',
      whereArgs: [userId, carId],
    );
  }

  /// Get all favorite cars for a user
  /// Returns CarPreview objects by joining with cars table
  Future<List<CarPreview>> getFavorites(int userId) async {
    final db = await _database;
    
    final result = await db.rawQuery('''
      SELECT c.*, a.name AS agency_name, ci.image_url AS main_image
      FROM favorits f
      INNER JOIN cars c ON f.car_id = c.id
      LEFT JOIN agencies a ON c.agency_id = a.id
      LEFT JOIN car_images ci ON c.id = ci.car_id AND ci.is_main = 1
      WHERE f.user_id = ?
      ORDER BY c.created_at DESC
    ''', [userId]);

    return result.map((row) {
      int numOfDays = 1;
      double price = 0.0;

      final pricingJson = row['pricing_json'] as String?;
      if (pricingJson != null) {
        try {
          final pricingData = jsonDecode(pricingJson) as Map<String, dynamic>;
          numOfDays = (pricingData['numOfDays'] as num?)?.toInt() ?? 1;
          price = (pricingData['price'] as num?)?.toDouble() ?? 0.0;
        } catch (e) {
          numOfDays = 1;
          price = 0.0;
        }
      }

      // Create a transformed row with parsed pricing
      final transformedRow = Map<String, dynamic>.from(row);
      transformedRow['numOfDays'] = numOfDays;
      transformedRow['price'] = price;

      return CarPreview.fromMap(transformedRow);
    }).toList();
  }

  /// Check if a car is in user's favorites
  Future<bool> isFavorite(int userId, int carId) async {
    final db = await _database;
    final result = await db.query(
      _tableName,
      where: 'user_id = ? AND car_id = ?',
      whereArgs: [userId, carId],
    );
    return result.isNotEmpty;
  }

  /// Get count of favorites for a user
  Future<int> getFavoritesCount(int userId) async {
    final db = await _database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM favorits WHERE user_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Remove all favorites for a user
  Future<void> clearFavorites(int userId) async {
    final db = await _database;
    await db.delete(
      _tableName,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}
