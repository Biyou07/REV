import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/car_model.dart';
import 'dart:convert';

/// Car Repository - handles all car-related database operations
class CarRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'cars';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Known categories for the home screen
  static const List<String> homeCategories = [
    'event',
    'family',
    'vacation',
    'business',
    'airport transfer',
    'adventure / off-road',
    'luxury / vip',
    'daily commute',
  ];

  /// Fetch cars for home screen per category
  /// - `category`: category name ('all' for all categories)
  Future<List<CarPreview>> getCarsForHome({
    required String category,
  }) async {
    final db = await _dbHelper.database;

    // If category is "all", fetch for all known categories
    if (category.toLowerCase() == 'all') {
      List<CarPreview> combined = [];
      for (final cat in homeCategories) {
        final cars = await _fetchCarsByCategory(db, cat);
        combined.addAll(cars);
      }
      return combined;
    } else {
      // Fetch cars only for the requested category
      return _fetchCarsByCategory(db, category);
    }
  }

  /// Private helper method to fetch cars for a specific category
  Future<List<CarPreview>> _fetchCarsByCategory(
      Database db, String category) async {
    final result = await db.rawQuery('''
      SELECT c.id, c.brand, c.model, c.year, c.category,
             c.pricing_json,
             c.average_rating,
             c.reviews_count,
             ci.image_url AS main_image
      FROM cars c
      LEFT JOIN car_images ci
        ON c.id = ci.car_id AND ci.is_main = 1
      WHERE c.category = ?
      ORDER BY c.created_at DESC;
    ''', [category]);

    return result.map((row) {
      // Parse pricing_json to extract the price
      // Expected format: {"days": 3, "price": 100}
      double pricing = 0.0;
      final pricingJson = row['pricing_json'] as String?;
      if (pricingJson != null) {
        try {
          final pricingData = jsonDecode(pricingJson) as Map<String, dynamic>;
          // Extract price from the JSON structure
          if (pricingData.containsKey('price')) {
            pricing = (pricingData['price'] as num).toDouble();
          }
        } catch (e) {
          pricing = 0.0;
        }
      }

      // Transform row to match CarPreview.fromMap expectations
      final transformedRow = Map<String, dynamic>.from(row);
      transformedRow['pricing_json'] = pricing; // Replace JSON string with parsed number
      
      return CarPreview.fromMap(transformedRow);
    }).toList();
  }

  /// Insert a new car
  Future<int> insertCar(CarModel car) async {
    final db = await _database;
    return await db.insert(_tableName, car.toMap());
  }

  /// Get car by ID
  Future<CarModel?> getCarById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return CarModel.fromMap(maps.first);
  }

  /// Get all cars
  Future<List<CarModel>> getAllCars() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(_tableName);
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Get cars by agency ID
  Future<List<CarModel>> getCarsByAgencyId(int agencyId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'agency_id = ?',
      whereArgs: [agencyId],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Get cars by category
  Future<List<CarModel>> getCarsByCategory(String category) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'category = ?',
      whereArgs: [category],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Get cars by type (sedan, hatchback, suv, etc.)
  Future<List<CarModel>> getCarsByType(String type) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'type = ?',
      whereArgs: [type],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Get available cars
  Future<List<CarModel>> getAvailableCars() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'availability_status = ?',
      whereArgs: ['available'],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }

  /// Update car
  Future<int> updateCar(CarModel car) async {
    final db = await _database;
    return await db.update(
      _tableName,
      car.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [car.id],
    );
  }

  /// Delete car
  Future<int> deleteCar(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Search cars by brand or model
  Future<List<CarModel>> searchCars(String query) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'brand LIKE ? OR model LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return maps.map((map) => CarModel.fromMap(map)).toList();
  }
}

