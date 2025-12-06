import 'package:sqflite/sqflite.dart';
import '../databases/db_helper.dart';
import '../models/payment_model.dart';

/// Payment Repository - handles all payment-related database operations
class PaymentRepository {
  final DBHelper _dbHelper = DBHelper();
  static const String _tableName = 'payments';

  /// Get database instance
  Future<Database> get _database => _dbHelper.database;

  /// Insert a new payment
  Future<int> insertPayment(PaymentModel payment) async {
    final db = await _database;
    return await db.insert(_tableName, payment.toMap());
  }

  /// Get payment by ID
  Future<PaymentModel?> getPaymentById(int id) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return PaymentModel.fromMap(maps.first);
  }

  /// Get all payments
  Future<List<PaymentModel>> getAllPayments() async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => PaymentModel.fromMap(map)).toList();
  }

  /// Get payments by reservation ID
  Future<List<PaymentModel>> getPaymentsByReservationId(
    int reservationId,
  ) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'reservation_id = ?',
      whereArgs: [reservationId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => PaymentModel.fromMap(map)).toList();
  }

  /// Get payments by status
  Future<List<PaymentModel>> getPaymentsByStatus(String status) async {
    final db = await _database;
    final List<Map<String, dynamic>> maps = await db.query(
      _tableName,
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => PaymentModel.fromMap(map)).toList();
  }

  /// Update payment
  Future<int> updatePayment(PaymentModel payment) async {
    final db = await _database;
    return await db.update(
      _tableName,
      payment.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [payment.id],
    );
  }

  /// Delete payment
  Future<int> deletePayment(int id) async {
    final db = await _database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

