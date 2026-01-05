import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../../domain/entities/rental.dart';
import 'dart:convert';

/// Rentals Repository - handles rental records database operations
class RentalsRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'rentals';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Add a new rental record
  Future<int> addRental({
    required int userId,
    required int carId,
    required DateTime startDate,
    required DateTime endDate,
    required double price,
    String status = 'active',
    String? pickupLocation,
    String? dropoffLocation,
  }) async {
    final db = await _database;
    
    return await db.insert(
      _tableName,
      {
        'customer_id': userId,
        'car_id': carId,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'total_price': price,
        'status': status,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Get all rentals for a user with car details
  Future<List<Rental>> getRentals(int userId) async {
    final db = await _database;
    
    final result = await db.rawQuery('''
      SELECT 
        r.id,
        r.customer_id,
        r.car_id,
        r.start_date,
        r.end_date,
        r.total_price,
        r.status,
        c.brand,
        c.model,
        c.year,
        ci.image_url AS main_image,
        a.name AS agency_name,
        c.average_rating
      FROM rentals r
      INNER JOIN cars c ON r.car_id = c.id
      LEFT JOIN car_images ci ON c.id = ci.car_id AND ci.is_main = 1
      LEFT JOIN agencies a ON c.agency_id = a.id
      WHERE r.customer_id = ?
      ORDER BY r.start_date DESC
    ''', [userId]);

    return result.map((row) => Rental.fromMap(row)).toList();
  }

  /// Get a specific rental by ID
  Future<Rental?> getRentalById(int rentalId) async {
    final db = await _database;
    
    final result = await db.rawQuery('''
      SELECT 
        r.id,
        r.customer_id,
        r.car_id,
        r.start_date,
        r.end_date,
        r.total_price,
        r.status,
        c.brand,
        c.model,
        c.year,
        ci.image_url AS main_image,
        a.name AS agency_name,
        c.average_rating
      FROM rentals r
      INNER JOIN cars c ON r.car_id = c.id
      LEFT JOIN car_images ci ON c.id = ci.car_id AND ci.is_main = 1
      LEFT JOIN agencies a ON c.agency_id = a.id
      WHERE r.id = ?
    ''', [rentalId]);

    if (result.isEmpty) return null;
    return Rental.fromMap(result.first);
  }

  /// Update rental status
  Future<void> updateRentalStatus(int rentalId, String status) async {
    final db = await _database;
    await db.update(
      _tableName,
      {'status': status},
      where: 'id = ?',
      whereArgs: [rentalId],
    );
  }

  /// Delete a rental
  Future<void> deleteRental(int rentalId) async {
    final db = await _database;
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [rentalId],
    );
  }

  /// Get count of rentals for a user
  Future<int> getRentalsCount(int userId) async {
    final db = await _database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM $_tableName WHERE customer_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Get active rentals for a user
  Future<List<Rental>> getActiveRentals(int userId) async {
    final db = await _database;
    
    final result = await db.rawQuery('''
      SELECT 
        r.id,
        r.customer_id,
        r.car_id,
        r.start_date,
        r.end_date,
        r.total_price,
        r.status,
        c.brand,
        c.model,
        c.year,
        ci.image_url AS main_image,
        a.name AS agency_name,
        c.average_rating
      FROM rentals r
      INNER JOIN cars c ON r.car_id = c.id
      LEFT JOIN car_images ci ON c.id = ci.car_id AND ci.is_main = 1
      LEFT JOIN agencies a ON c.agency_id = a.id
      WHERE r.customer_id = ? AND r.status = 'active'
      ORDER BY r.start_date DESC
    ''', [userId]);

    return result.map((row) => Rental.fromMap(row)).toList();
  }
}
