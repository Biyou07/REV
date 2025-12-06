import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/review_model.dart';

/// Review Repository - handles all review-related database operations
class ReviewRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'reviews';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Insert a new review
  Future<int> insertReview(ReviewModel review) async {
    final db = await _database;
    return await db.insert(_tableName, review.toMap());
  }

  /// Get review by ID
  Future<ReviewModel?> getReviewById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return ReviewModel.fromMap(maps.first);
  }

  /// Get all reviews
  Future<List<ReviewModel>> getAllReviews() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => ReviewModel.fromMap(map)).toList();
  }

  /// Get reviews by reservation ID
  Future<ReviewModel?> getReviewByReservationId(int reservationId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'reservation_id = ?',
      whereArgs: [reservationId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return ReviewModel.fromMap(maps.first);
  }

  /// Get reviews by customer ID
  Future<List<ReviewModel>> getReviewsByCustomerId(int customerId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => ReviewModel.fromMap(map)).toList();
  }

  /// Get average rating for a car (requires joining with reservations)
  Future<double> getAverageRatingForCar(int carId) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT AVG(rating) as avg_rating
      FROM $_tableName r
      INNER JOIN reservations res ON r.reservation_id = res.id
      WHERE res.car_id = ?
    ''', [carId]);

    if (maps.isEmpty || maps.first['avg_rating'] == null) return 0.0;
    return (maps.first['avg_rating'] as num).toDouble();
  }

  /// Update review
  Future<int> updateReview(ReviewModel review) async {
    final db = await _database;
    return await db.update(
      _tableName,
      review.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [review.id],
    );
  }

  /// Delete review
  Future<int> deleteReview(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

