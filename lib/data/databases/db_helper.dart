import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

/// Database Helper using Factory Pattern
/// Manages SQLite database initialization and schema creation
class DBHelper {
  // Factory pattern - single instance
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;
  static const String _databaseName = 'car_rental.db';
  static const int _databaseVersion = 2; // INCREMENTED VERSION TO TRIGGER MIGRATION

  /// Get database instance (lazy initialization)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Initialize database and create tables
  Future<Database> _initDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Create all tables on database creation
  Future<void> _onCreate(Database db, int version) async {
    // 1. users table (created first as it's referenced by agencies)
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        first_name VARCHAR(100) NOT NULL,
        email VARCHAR(255) UNIQUE NOT NULL,
        theme VARCHAR(20) DEFAULT 'Dark',
        language VARCHAR(20) DEFAULT 'en',
        password_hash VARCHAR(255) NOT NULL
      )
    ''');

    // 2. agencies table
    await db.execute('''
      CREATE TABLE agencies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name VARCHAR(255) NOT NULL
      )
    ''');

    // 3. cars table (category is VARCHAR as SQLite doesn't support ENUM)
    await db.execute('''
      CREATE TABLE cars (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        agency_id INTEGER NOT NULL,
        category VARCHAR(50) NOT NULL,
        type VARCHAR(50),
        brand VARCHAR(100) NOT NULL,
        model VARCHAR(100) NOT NULL,
        year INTEGER CHECK (year >= 1990),
        transmission VARCHAR(20),
        fuel_type VARCHAR(20),
        seats INTEGER,
        doors INTEGER,
        color VARCHAR(50),
        pricing_json TEXT NOT NULL,
        description TEXT,
        average_rating REAL DEFAULT 0,
        reviews_count INTEGER DEFAULT 0,
        FOREIGN KEY (agency_id) REFERENCES agencies(id)
      )
    ''');

    // 4. car_images table
    await db.execute('''
      CREATE TABLE car_images (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        car_id INTEGER NOT NULL,
        image_url VARCHAR(255) NOT NULL,
        is_main BOOLEAN DEFAULT 0,
        position INTEGER DEFAULT 0,
        FOREIGN KEY (car_id) REFERENCES cars(id) ON DELETE CASCADE
      )
    ''');

    // 5. rentals table
    await db.execute('''
      CREATE TABLE rentals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        car_id INTEGER NOT NULL,
        start_date DATE NOT NULL,
        end_date DATE NOT NULL,
        total_price REAL NOT NULL,
        status VARCHAR(20) DEFAULT 'pending',
        FOREIGN KEY (customer_id) REFERENCES users(id),
        FOREIGN KEY (car_id) REFERENCES cars(id)
      )
    ''');

    // 6. favorits table
    await db.execute('''
      CREATE TABLE favorits (
        user_id INTEGER NOT NULL,
        car_id INTEGER NOT NULL,
        PRIMARY KEY (user_id, car_id),
        FOREIGN KEY (user_id) REFERENCES users(id),
        FOREIGN KEY (car_id) REFERENCES cars(id)
    )
    ''');
  }

  /// Handle database upgrades
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add rentals table if it doesn't exist
      await db.execute('''
        CREATE TABLE IF NOT EXISTS rentals (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          customer_id INTEGER NOT NULL,
          car_id INTEGER NOT NULL,
          start_date DATE NOT NULL,
          end_date DATE NOT NULL,
          total_price REAL NOT NULL,
          status VARCHAR(20) DEFAULT 'pending',
          FOREIGN KEY (customer_id) REFERENCES users(id),
          FOREIGN KEY (car_id) REFERENCES cars(id)
        )
      ''');

      // Add favorits table if it doesn't exist
      await db.execute('''
        CREATE TABLE IF NOT EXISTS favorits (
          user_id INTEGER NOT NULL,
          car_id INTEGER NOT NULL,
          PRIMARY KEY (user_id, car_id),
          FOREIGN KEY (user_id) REFERENCES users(id),
          FOREIGN KEY (car_id) REFERENCES cars(id)
        )
      ''');
    }
  }

  /// Close database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  /// Delete database (useful for testing/reset)
  Future<void> deleteDatabase() async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, _databaseName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
