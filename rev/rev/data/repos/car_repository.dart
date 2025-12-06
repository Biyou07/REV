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

  /// Fetch cars for the home screen per category
  Future<List<CarPreview>> getCarsForHome({required String category}) async {
    final db = await _dbHelper.database;

    if (category.toLowerCase() == 'all') {
      List<CarPreview> combined = [];
      for (final cat in homeCategories) {
        final cars = await _fetchCarsByCategory(db, cat);
        combined.addAll(cars);
      }
      return combined;
    } else {
      return _fetchCarsByCategory(db, category);
    }
  }

  /// Private helper method to fetch cars by category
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
      int numOfDays = 1;
      double price = 0.0;

      final pricingJson = row['pricing_json'] as String?;

      if (pricingJson != null) {
        try {
          final pricingData =
              jsonDecode(pricingJson) as Map<String, dynamic>;

          numOfDays = (pricingData['numOfDays'] as num?)?.toInt() ?? 1;
          price = (pricingData['price'] as num?)?.toDouble() ?? 0.0;
        } catch (e) {
          numOfDays = 1;
          price = 0.0;
        }
      }

      // Create a new map that CarPreview.fromMap expects
      final transformedRow = Map<String, dynamic>.from(row);

      transformedRow['numOfDays'] = numOfDays;
      transformedRow['price'] = price;

      return CarPreview.fromMap(transformedRow);
    }).toList();
  }


  /// Get car by ID
  Future<CarPreview?> getCarById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return CarPreview.fromMap(maps.first);
  }

  /// Get full car details by ID with all attributes and agency name
  Future<CarDetails?> getCarDetailsById(int id) async {
    final db = await _database;
    final result = await db.rawQuery('''
      SELECT c.*, a.name AS agency_name
      FROM cars c
      LEFT JOIN agencies a ON c.agency_id = a.id
      WHERE c.id = ?
    ''', [id]);

    if (result.isEmpty) return null;
    return CarDetails.fromMap(result.first);
  }
}