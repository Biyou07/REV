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
  static const int _databaseVersion = 1;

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

  /// Create all tables on database creation AND insert all initial data
  Future<void> _onCreate(Database db, int version) async {
    // --- 1. USERS TABLE (Created first as it's referenced by agencies) ---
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

    // --- 2. AGENCIES TABLE & INSERTION ---
    await db.execute('''
      CREATE TABLE agencies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name VARCHAR(255) NOT NULL
      )
    ''');

    // INSERT 20 AGENCIES
    await db.execute('''
      INSERT INTO agencies (id, name) VALUES
      (1, 'Central Mobility Group'),
      (2, 'City Drive Rentals'),
      (3, 'Executive Transport Solutions'),
      (4, 'Coastal Car Hire'),
      (5, 'The Commuter Fleet'),
      (6, 'Global Auto Connect'),
      (7, 'Desert Wheels Agency'),
      (8, 'Mountain Road Services'),
      (9, 'Prime VIP Vehicle Leasing'),
      (10, 'Airport Quick Rent'),
      (11, 'Family Voyager Cars'),
      (12, 'Event Car Concierge'),
      (13, 'Urban Adventure Rentals'),
      (14, 'Vacation Getaway Fleet'),
      (15, 'Business Class Mobility'),
      (16, 'Off-Road Explorer Hub'),
      (17, 'EcoDrive Hybrid Rentals'),
      (18, 'Luxury Star Rentals'),
      (19, 'Dependable Daily Drivers'),
      (20, 'Premium Sedan Service');
    ''');

    // --- 3. CARS TABLE & INSERTION ---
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

    // INSERT 100 CARS (Note: Car IDs 1-100 are automatically generated here)
    await db.execute('''
      INSERT INTO cars (agency_id, category, type, brand, model, year, transmission, fuel_type, seats, doors, color, pricing_json, description, average_rating, reviews_count) VALUES
      (5, 'daily commute', 'sedan', 'Toyota', 'Corolla', 2019, 'Automatic', 'Gasoline', 5, 4, 'White', '{"numOfDays":1,"price":45}', 'Reliable and fuel-efficient for city driving.', 4.5, 120),
      (12, 'family', 'suv', 'Honda', 'CR-V', 2021, 'Automatic', 'Gasoline', 5, 4, 'Silver', '{"numOfDays":1,"price":65}', 'Spacious family SUV with modern safety features.', 4.7, 85),
      (3, 'business', 'sedan', 'BMW', '3 Series', 2022, 'Automatic', 'Diesel', 5, 4, 'Black', '{"numOfDays":1,"price":95}', 'Luxury sedan perfect for business meetings.', 4.8, 40),
      (18, 'adventure / off-road', 'suv', 'Jeep', 'Wrangler', 2020, 'Manual', 'Gasoline', 4, 2, 'Red', '{"numOfDays":1,"price":110}', 'Rugged 4x4 for outdoor adventures.', 4.6, 92),
      (1, 'vacation', 'minivan', 'Chrysler', 'Pacifica', 2018, 'Automatic', 'Gasoline', 7, 5, 'Blue', '{"numOfDays":1,"price":75}', 'Perfect for large family road trips.', 4.4, 60),
      (9, 'daily commute', 'hatchback', 'Volkswagen', 'Golf', 2017, 'Manual', 'Diesel', 5, 4, 'Grey', '{"numOfDays":1,"price":40}', 'Compact and easy to park.', 4.3, 150),
      (15, 'luxury / vip', 'sedan', 'Mercedes-Benz', 'S-Class', 2023, 'Automatic', 'Hybrid', 5, 4, 'Black', '{"numOfDays":1,"price":250}', 'Ultimate luxury and comfort.', 4.9, 25),
      (20, 'event', 'coupe', 'Ford', 'Mustang', 2020, 'Automatic', 'Gasoline', 4, 2, 'Yellow', '{"numOfDays":1,"price":90}', 'Stand out at any event with this muscle car.', 4.7, 110),
      (2, 'airport transfer', 'van', 'Mercedes-Benz', 'V-Class', 2021, 'Automatic', 'Diesel', 7, 4, 'Black', '{"numOfDays":1,"price":120}', 'Executive transport for groups.', 4.8, 75),
      (7, 'daily commute', 'sedan', 'Hyundai', 'Elantra', 2016, 'Automatic', 'Gasoline', 5, 4, 'Blue', '{"numOfDays":1,"price":35}', 'Budget-friendly daily driver.', 4.2, 180),
      (11, 'family', 'suv', 'Toyota', 'RAV4', 2022, 'Automatic', 'Hybrid', 5, 4, 'White', '{"numOfDays":1,"price":70}', 'Eco-friendly family transport.', 4.8, 55),
      (6, 'business', 'sedan', 'Audi', 'A6', 2021, 'Automatic', 'Diesel', 5, 4, 'Grey', '{"numOfDays":1,"price":100}', 'Professional and sleek aesthetic.', 4.6, 45),
      (19, 'adventure / off-road', 'pickup', 'Ford', 'F-150', 2019, 'Automatic', 'Gasoline', 5, 4, 'Red', '{"numOfDays":1,"price":85}', 'Powerful truck for heavy loads.', 4.5, 88),
      (4, 'vacation', 'convertible', 'Mazda', 'MX-5 Miata', 2018, 'Manual', 'Gasoline', 2, 2, 'Red', '{"numOfDays":1,"price":80}', 'Fun in the sun for two.', 4.7, 95),
      (14, 'luxury / vip', 'suv', 'Land Rover', 'Range Rover', 2022, 'Automatic', 'Gasoline', 5, 4, 'White', '{"numOfDays":1,"price":300}', 'Top-tier luxury SUV.', 4.8, 30),
      (8, 'daily commute', 'crossover', 'Nissan', 'Qashqai', 2017, 'Manual', 'Diesel', 5, 4, 'Black', '{"numOfDays":1,"price":50}', 'Popular crossover for city living.', 4.4, 130),
      (13, 'event', 'sedan', 'Tesla', 'Model S', 2021, 'Automatic', 'Electric', 5, 4, 'Red', '{"numOfDays":1,"price":150}', 'High-performance electric sedan.', 4.9, 65),
      (5, 'family', 'suv', 'Kia', 'Sorento', 2020, 'Automatic', 'Gasoline', 7, 5, 'Grey', '{"numOfDays":1,"price":75}', 'Versatile seating for larger families.', 4.5, 70),
      (10, 'airport transfer', 'sedan', 'Lexus', 'ES', 2019, 'Automatic', 'Hybrid', 5, 4, 'Silver', '{"numOfDays":1,"price":90}', 'Quiet and comfortable ride.', 4.7, 50),
      (16, 'adventure / off-road', 'suv', 'Toyota', 'Land Cruiser', 2015, 'Automatic', 'Diesel', 7, 4, 'White', '{"numOfDays":1,"price":130}', 'Legendary off-road capability.', 4.8, 140),
      (1, 'daily commute', 'hatchback', 'Honda', 'Fit', 2016, 'Automatic', 'Gasoline', 5, 4, 'Yellow', '{"numOfDays":1,"price":30}', 'Small footprint, big cargo space.', 4.3, 160),
      (17, 'business', 'sedan', 'Volvo', 'S90', 2021, 'Automatic', 'Hybrid', 5, 4, 'Blue', '{"numOfDays":1,"price":95}', 'Scandinavian design and safety.', 4.7, 35),
      (2, 'vacation', 'suv', 'Subaru', 'Outback', 2019, 'Automatic', 'Gasoline', 5, 4, 'Green', '{"numOfDays":1,"price":70}', 'Great for camping trips.', 4.6, 100),
      (12, 'luxury / vip', 'coupe', 'Porsche', '911', 2022, 'Automatic', 'Gasoline', 4, 2, 'Silver', '{"numOfDays":1,"price":400}', 'Iconic sports car experience.', 5.0, 15),
      (20, 'event', 'convertible', 'BMW', 'Z4', 2020, 'Automatic', 'Gasoline', 2, 2, 'Black', '{"numOfDays":1,"price":110}', 'Stylish roadster for special occasions.', 4.6, 40),
      (3, 'daily commute', 'sedan', 'Chevrolet', 'Malibu', 2018, 'Automatic', 'Gasoline', 5, 4, 'White', '{"numOfDays":1,"price":45}', 'Comfortable American sedan.', 4.1, 90),
      (15, 'family', 'minivan', 'Honda', 'Odyssey', 2019, 'Automatic', 'Gasoline', 8, 5, 'Blue', '{"numOfDays":1,"price":80}', 'The ultimate people mover.', 4.6, 75),
      (18, 'business', 'suv', 'Lincoln', 'Aviator', 2021, 'Automatic', 'Gasoline', 7, 4, 'Black', '{"numOfDays":1,"price":115}', 'American luxury SUV.', 4.5, 25),
      (7, 'adventure / off-road', 'pickup', 'Toyota', 'Tacoma', 2018, 'Manual', 'Gasoline', 5, 4, 'Grey', '{"numOfDays":1,"price":85}', 'Durable mid-size truck.', 4.6, 115),
      (9, 'airport transfer', 'suv', 'Chevrolet', 'Suburban', 2020, 'Automatic', 'Gasoline', 8, 4, 'Black', '{"numOfDays":1,"price":130}', 'Massive luggage capacity.', 4.5, 60),
      (6, 'daily commute', 'sedan', 'Mazda', '3', 2021, 'Automatic', 'Gasoline', 5, 4, 'Red', '{"numOfDays":1,"price":50}', 'Sporty handling for a commute.', 4.7, 55),
      (14, 'vacation', 'crossover', 'Hyundai', 'Tucson', 2022, 'Automatic', 'Hybrid', 5, 4, 'Silver', '{"numOfDays":1,"price":65}', 'Modern tech and good mileage.', 4.6, 40),
      (4, 'luxury / vip', 'sedan', 'Bentley', 'Flying Spur', 2023, 'Automatic', 'Gasoline', 5, 4, 'Green', '{"numOfDays":1,"price":600}', 'Unmatched prestige.', 5.0, 10),
      (13, 'event', 'suv', 'Cadillac', 'Escalade', 2021, 'Automatic', 'Gasoline', 7, 4, 'White', '{"numOfDays":1,"price":200}', 'Bold styling for entrances.', 4.7, 45),
      (8, 'family', 'sedan', 'Honda', 'Accord', 2018, 'Automatic', 'Gasoline', 5, 4, 'Grey', '{"numOfDays":1,"price":55}', 'Spacious rear seating.', 4.6, 125),
      (11, 'business', 'sedan', 'Jaguar', 'XF', 2019, 'Automatic', 'Diesel', 5, 4, 'Blue', '{"numOfDays":1,"price":90}', 'British charm and performance.', 4.4, 50),
      (1, 'daily commute', 'hatchback', 'Toyota', 'Yaris', 2015, 'Manual', 'Gasoline', 5, 2, 'Red', '{"numOfDays":1,"price":25}', 'Super compact and cheap.', 4.0, 190),
      (19, 'adventure / off-road', 'suv', 'Ford', 'Bronco', 2022, 'Automatic', 'Gasoline', 4, 2, 'Yellow', '{"numOfDays":1,"price":120}', 'Retro styling with off-road chops.', 4.8, 35),
      (5, 'vacation', 'convertible', 'Ford', 'Mustang', 2019, 'Automatic', 'Gasoline', 4, 2, 'Orange', '{"numOfDays":1,"price":95}', 'Drop top American muscle.', 4.6, 80),
      (16, 'luxury / vip', 'sedan', 'Rolls-Royce', 'Ghost', 2022, 'Automatic', 'Gasoline', 5, 4, 'Black', '{"numOfDays":1,"price":800}', 'The pinnacle of motoring.', 5.0, 5),
      (10, 'airport transfer', 'van', 'Volkswagen', 'Transporter', 2018, 'Manual', 'Diesel', 9, 4, 'Silver', '{"numOfDays":1,"price":100}', 'Reliable shuttle bus.', 4.3, 110),
      (17, 'family', 'crossover', 'Ford', 'Escape', 2017, 'Automatic', 'Gasoline', 5, 4, 'Blue', '{"numOfDays":1,"price":55}', 'Practical daily crossover.', 4.2, 105),
      (2, 'daily commute', 'sedan', 'Nissan', 'Altima', 2019, 'Automatic', 'Gasoline', 5, 4, 'White', '{"numOfDays":1,"price":50}', 'Zero gravity seats for comfort.', 4.3, 95),
      (12, 'business', 'coupe', 'Audi', 'A5', 2020, 'Automatic', 'Diesel', 4, 2, 'Grey', '{"numOfDays":1,"price":85}', 'Sleek corporate coupe.', 4.7, 50),
      (20, 'adventure / off-road', 'suv', 'Land Rover', 'Defender', 2021, 'Automatic', 'Diesel', 5, 4, 'Green', '{"numOfDays":1,"price":140}', 'Modern utilitarian luxury.', 4.8, 40),
      (3, 'event', 'sedan', 'Maserati', 'Ghibli', 2019, 'Automatic', 'Gasoline', 5, 4, 'Blue', '{"numOfDays":1,"price":160}', 'Italian flair and sound.', 4.5, 30),
      (9, 'family', 'suv', 'Volvo', 'XC90', 2020, 'Automatic', 'Hybrid', 7, 4, 'White', '{"numOfDays":1,"price":110}', 'Safest family hauler.', 4.8, 65),
      (14, 'vacation', 'suv', 'Jeep', 'Grand Cherokee', 2018, 'Automatic', 'Gasoline', 5, 4, 'Red', '{"numOfDays":1,"price":80}', 'Comfortable highway cruiser.', 4.4, 95),
      (6, 'luxury / vip', 'suv', 'Lamborghini', 'Urus', 2022, 'Automatic', 'Gasoline', 5, 4, 'Yellow', '{"numOfDays":1,"price":500}', 'Supercar performance in an SUV.', 4.9, 12),
      (18, 'daily commute', 'hatchback', 'Mini', 'Cooper', 2017, 'Manual', 'Gasoline', 4, 2, 'Green', '{"numOfDays":1,"price":55}', 'Go-kart handling.', 4.5, 100),
      (4, 'airport transfer', 'sedan', 'Toyota', 'Camry', 2021, 'Automatic', 'Hybrid', 5, 4, 'Black', '{"numOfDays":1,"price":60}', 'Standard for airport runs.', 4.6, 150),
      (15, 'business', 'sedan', 'Tesla', 'Model 3', 2022, 'Automatic', 'Electric', 5, 4, 'White', '{"numOfDays":1,"price":80}', 'Tech-forward business car.', 4.8, 90),
      (8, 'adventure / off-road', 'pickup', 'Chevrolet', 'Colorado', 2019, 'Automatic', 'Diesel', 5, 4, 'Blue', '{"numOfDays":1,"price":75}', 'Capable mid-size truck.', 4.4, 70),
      (11, 'family', 'wagon', 'Subaru', 'Forester', 2018, 'Automatic', 'Gasoline', 5, 4, 'Silver', '{"numOfDays":1,"price":65}', 'All-weather family car.', 4.6, 110),
      (13, 'event', 'coupe', 'Chevrolet', 'Camaro', 2020, 'Automatic', 'Gasoline', 4, 2, 'Black', '{"numOfDays":1,"price":90}', 'Aggressive styling.', 4.5, 80),
      (19, 'luxury / vip', 'sedan', 'Audi', 'A8', 2021, 'Automatic', 'Hybrid', 5, 4, 'Black', '{"numOfDays":1,"price":180}', 'Subtle luxury flagship.', 4.7, 25),
      (7, 'daily commute', 'sedan', 'Kia', 'Forte', 2019, 'Automatic', 'Gasoline', 5, 4, 'Grey', '{"numOfDays":1,"price":35}', 'Good value commuter.', 4.2, 100),
      (1, 'vacation', 'crossover', 'Kia', 'Sportage', 2020, 'Automatic', 'Gasoline', 5, 4, 'Orange', '{"numOfDays":1,"price":55}', 'Distinctive styling.', 4.4, 85),
      (16, 'business', 'suv', 'BMW', 'X5', 2021, 'Automatic', 'Diesel', 5, 4, 'White', '{"numOfDays":1,"price":120}', 'Executive SUV choice.', 4.8, 55),
      (10, 'adventure / off-road', 'suv', 'Mercedes-Benz', 'G-Class', 2020, 'Automatic', 'Gasoline', 5, 4, 'Black', '{"numOfDays":1,"price":350}', 'Status symbol off-roader.', 4.9, 40),
      (20, 'airport transfer', 'van', 'Ford', 'Transit', 2019, 'Automatic', 'Gasoline', 12, 4, 'White', '{"numOfDays":1,"price":110}', 'High capacity transport.', 4.2, 90),
      (2, 'family', 'suv', 'Mazda', 'CX-5', 2021, 'Automatic', 'Gasoline', 5, 4, 'Red', '{"numOfDays":1,"price":70}', 'Premium feel interior.', 4.7, 60),
      (5, 'daily commute', 'hatchback', 'Hyundai', 'i30', 2017, 'Manual', 'Diesel', 5, 4, 'Blue', '{"numOfDays":1,"price":40}', 'European styling.', 4.3, 115),
      (9, 'luxury / vip', 'convertible', 'Bentley', 'Continental GT', 2020, 'Automatic', 'Gasoline', 4, 2, 'Blue', '{"numOfDays":1,"price":550}', 'Grand touring perfection.', 4.9, 15),
      (12, 'event', 'sedan', 'Dodge', 'Charger', 2019, 'Automatic', 'Gasoline', 5, 4, 'Black', '{"numOfDays":1,"price":85}', 'Four-door muscle.', 4.5, 95),
      (17, 'business', 'sedan', 'Genesis', 'G80', 2021, 'Automatic', 'Gasoline', 5, 4, 'Grey', '{"numOfDays":1,"price":95}', 'Korean luxury alternative.', 4.7, 30),
      (3, 'vacation', 'suv', 'Chevrolet', 'Tahoe', 2019, 'Automatic', 'Gasoline', 8, 4, 'White', '{"numOfDays":1,"price":110}', 'Great for towing.', 4.4, 75),
      (14, 'adventure / off-road', 'pickup', 'Ram', '1500', 2020, 'Automatic', 'Gasoline', 5, 4, 'Black', '{"numOfDays":1,"price":90}', 'Luxury interior truck.', 4.7, 65),
      (18, 'family', 'sedan', 'Volkswagen', 'Passat', 2018, 'Automatic', 'Diesel', 5, 4, 'Silver', '{"numOfDays":1,"price":55}', 'Sensible family choice.', 4.4, 100),
      (6, 'daily commute', 'sedan', 'Honda', 'Civic', 2020, 'Automatic', 'Gasoline', 5, 4, 'Black', '{"numOfDays":1,"price":50}', 'Fun and reliable.', 4.6, 130),
      (8, 'airport transfer', 'suv', 'GMC', 'Yukon', 2019, 'Automatic', 'Gasoline', 8, 4, 'Black', '{"numOfDays":1,"price":125}', 'Premium large SUV.', 4.5, 55),
      (13, 'luxury / vip', 'coupe', 'Lexus', 'LC 500', 2021, 'Automatic', 'Hybrid', 4, 2, 'Red', '{"numOfDays":1,"price":200}', 'Concept car looks.', 4.8, 20),
      (11, 'event', 'sedan', 'Chrysler', '300', 2018, 'Automatic', 'Gasoline', 5, 4, 'White', '{"numOfDays":1,"price":70}', 'Classic American luxury.', 4.3, 80),
      (19, 'business', 'sedan', 'Alfa Romeo', 'Giulia', 2020, 'Automatic', 'Gasoline', 5, 4, 'Red', '{"numOfDays":1,"price":90}', 'Sporty Italian sedan.', 4.6, 45),
      (4, 'adventure / off-road', 'suv', 'Suzuki', 'Jimny', 2022, 'Manual', 'Gasoline', 4, 2, 'Green', '{"numOfDays":1,"price":65}', 'Compact off-road warrior.', 4.7, 50),
      (15, 'vacation', 'minivan', 'Toyota', 'Sienna', 2021, 'Automatic', 'Hybrid', 7, 5, 'Grey', '{"numOfDays":1,"price":80}', 'Fuel efficient hauler.', 4.8, 60),
      (7, 'daily commute', 'hatchback', 'Renault', 'Clio', 2016, 'Manual', 'Gasoline', 5, 4, 'Red', '{"numOfDays":1,"price":30}', 'French city car.', 4.1, 140),
      (20, 'family', 'suv', 'Audi', 'Q5', 2019, 'Automatic', 'Diesel', 5, 4, 'Blue', '{"numOfDays":1,"price":85}', 'Premium family SUV.', 4.6, 80),
      (1, 'luxury / vip', 'sedan', 'Maybach', 'S580', 2022, 'Automatic', 'Gasoline', 4, 4, 'Black', '{"numOfDays":1,"price":900}', 'Chauffeur driven ready.', 5.0, 5),
      (5, 'event', 'convertible', 'Chevrolet', 'Corvette', 2021, 'Automatic', 'Gasoline', 2, 2, 'Red', '{"numOfDays":1,"price":250}', 'Mid-engine supercar.', 4.9, 35),
      (16, 'business', 'suv', 'Porsche', 'Cayenne', 2020, 'Automatic', 'Hybrid', 5, 4, 'Black', '{"numOfDays":1,"price":140}', 'Sporty business SUV.', 4.8, 45),
      (10, 'adventure / off-road', 'pickup', 'Nissan', 'Frontier', 2017, 'Manual', 'Gasoline', 5, 4, 'Silver', '{"numOfDays":1,"price":60}', 'No-nonsense truck.', 4.3, 85),
      (2, 'daily commute', 'sedan', 'Subaru', 'Impreza', 2019, 'Automatic', 'Gasoline', 5, 4, 'Blue', '{"numOfDays":1,"price":50}', 'AWD standard.', 4.5, 95),
      (9, 'vacation', 'suv', 'Dodge', 'Durango', 2018, 'Automatic', 'Gasoline', 7, 4, 'Grey', '{"numOfDays":1,"price":80}', 'Muscle SUV.', 4.4, 70),
      (12, 'airport transfer', 'sedan', 'Hyundai', 'Sonata', 2020, 'Automatic', 'Hybrid', 5, 4, 'White', '{"numOfDays":1,"price":55}', 'Sharp design and efficient.', 4.5, 80),
      (17, 'family', 'crossover', 'Toyota', 'Venza', 2021, 'Automatic', 'Hybrid', 5, 4, 'Black', '{"numOfDays":1,"price":75}', 'Upscale crossover.', 4.7, 40),
      (14, 'luxury / vip', 'suv', 'Rolls-Royce', 'Cullinan', 2023, 'Automatic', 'Gasoline', 5, 4, 'White', '{"numOfDays":1,"price":1200}', 'The most expensive SUV.', 5.0, 3),
      (3, 'event', 'coupe', 'BMW', 'M4', 2021, 'Automatic', 'Gasoline', 4, 2, 'Green', '{"numOfDays":1,"price":160}', 'Track ready performance.', 4.8, 30),
      (8, 'business', 'sedan', 'Lexus', 'LS', 2019, 'Automatic', 'Hybrid', 5, 4, 'Black', '{"numOfDays":1,"price":110}', 'Japanese craftsmanship.', 4.7, 35),
      (18, 'adventure / off-road', 'suv', 'Toyota', '4Runner', 2018, 'Automatic', 'Gasoline', 5, 4, 'Grey', '{"numOfDays":1,"price":90}', 'Old school tough.', 4.8, 120),
      (6, 'daily commute', 'crossover', 'Honda', 'HR-V', 2019, 'Automatic', 'Gasoline', 5, 4, 'Blue', '{"numOfDays":1,"price":45}', 'Magic seats versatility.', 4.4, 110),
      (13, 'vacation', 'convertible', 'Mini', 'Cooper Convertible', 2018, 'Automatic', 'Gasoline', 4, 2, 'Yellow', '{"numOfDays":1,"price":75}', 'Fun holiday car.', 4.5, 65),
      (11, 'family', 'suv', 'Volkswagen', 'Tiguan', 2020, 'Automatic', 'Gasoline', 7, 4, 'White', '{"numOfDays":1,"price":70}', 'European family hauler.', 4.5, 90),
      (19, 'airport transfer', 'van', 'Peugeot', 'Traveller', 2020, 'Manual', 'Diesel', 9, 4, 'Grey', '{"numOfDays":1,"price":105}', 'Comfortable group travel.', 4.4, 40),
      (4, 'luxury / vip', 'sedan', 'Mercedes-Benz', 'E-Class', 2021, 'Automatic', 'Diesel', 5, 4, 'Silver', '{"numOfDays":1,"price":110}', 'The heart of the brand.', 4.8, 60),
      (15, 'event', 'coupe', 'Toyota', 'Supra', 2020, 'Automatic', 'Gasoline', 2, 2, 'Red', '{"numOfDays":1,"price":130}', 'Sports car legend.', 4.7, 50),
      (7, 'business', 'suv', 'Volvo', 'XC60', 2021, 'Automatic', 'Hybrid', 5, 4, 'Blue', '{"numOfDays":1,"price":85}', 'Smart understated luxury.', 4.8, 55),
      (20, 'adventure / off-road', 'pickup', 'GMC', 'Canyon', 2019, 'Automatic', 'Gasoline', 5, 4, 'Red', '{"numOfDays":1,"price":65}', 'Premium small truck.', 4.4, 50),
      (10, 'daily commute', 'sedan', 'Kia', 'Optima', 2018, 'Automatic', 'Gasoline', 5, 4, 'White', '{"numOfDays":1,"price":45}', 'Feature packed value.', 4.3, 110),
      (5, 'daily commute', 'sedan', 'Toyota', 'Corolla', 2020, 'Automatic', 'Gasoline', 5, 4, 'Black', '{"numOfDays":1,"price":48}', 'Newer model, great fuel economy.', 4.6, 150),
      (12, 'family', 'suv', 'Honda', 'CR-V', 2023, 'Automatic', 'Hybrid', 5, 4, 'Blue', '{"numOfDays":1,"price":75}', 'The latest in safety and efficiency.', 4.9, 30),
      (3, 'business', 'sedan', 'BMW', '5 Series', 2021, 'Automatic', 'Diesel', 5, 4, 'Silver', '{"numOfDays":1,"price":110}', 'Spacious executive comfort.', 4.7, 50),
      (18, 'adventure / off-road', 'suv', 'Land Rover', 'Discovery', 2019, 'Automatic', 'Diesel', 7, 4, 'Green', '{"numOfDays":1,"price":150}', 'Capable luxury off-roader.', 4.5, 70),
      (1, 'vacation', 'suv', 'Ford', 'Explorer', 2020, 'Automatic', 'Gasoline', 7, 4, 'Red', '{"numOfDays":1,"price":85}', 'Three rows for the whole family.', 4.6, 90),
      (9, 'daily commute', 'hatchback', 'Hyundai', 'Veloster', 2018, 'Manual', 'Gasoline', 4, 3, 'Yellow', '{"numOfDays":1,"price":45}', 'Unique styling, fun to drive.', 4.4, 110),
      (15, 'luxury / vip', 'sedan', 'Audi', 'A8', 2023, 'Automatic', 'Hybrid', 5, 4, 'White', '{"numOfDays":1,"price":280}', 'State-of-the-art technology and comfort.', 4.9, 15),
      (20, 'event', 'convertible', 'Mercedes-Benz', 'E-Class Cabriolet', 2022, 'Automatic', 'Gasoline', 4, 2, 'Red', '{"numOfDays":1,"price":130}', 'Elegant open-top experience.', 4.7, 35),
      (2, 'airport transfer', 'van', 'Dodge', 'Grand Caravan', 2017, 'Automatic', 'Gasoline', 7, 5, 'Grey', '{"numOfDays":1,"price":60}', 'Basic and reliable group transit.', 4.1, 100),
      (7, 'daily commute', 'sedan', 'Nissan', 'Versa', 2015, 'Automatic', 'Gasoline', 5, 4, 'Silver', '{"numOfDays":1,"price":28}', 'Highly economical city car.', 4.0, 160),
      (11, 'family', 'suv', 'Volkswagen', 'Atlas', 2021, 'Automatic', 'Gasoline', 7, 4, 'Black', '{"numOfDays":1,"price":80}', 'Spacious German engineering.', 4.7, 45);
    ''');

    // --- 4. CAR_IMAGES TABLE & INSERTION ---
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

    // INSERT 100 MAIN CAR IMAGES (Car IDs 1-100 match the rows above)
    await db.execute('''
      INSERT INTO car_images (car_id, image_url, is_main, position) VALUES
      (1, 'https://loremflickr.com/640/480/Toyota,Corolla,White/all', 1, 0),
      (2, 'https://loremflickr.com/640/480/Honda,CR-V,Silver/all', 1, 0),
      (3, 'https://loremflickr.com/640/480/BMW,3Series,Black/all', 1, 0),
      (4, 'https://loremflickr.com/640/480/Jeep,Wrangler,Red/all', 1, 0),
      (5, 'https://loremflickr.com/640/480/Chrysler,Pacifica,Blue/all', 1, 0),
      (6, 'https://loremflickr.com/640/480/Volkswagen,Golf,Grey/all', 1, 0),
      (7, 'https://loremflickr.com/640/480/Mercedes,S-Class,Black/all', 1, 0),
      (8, 'https://loremflickr.com/640/480/Ford,Mustang,Yellow/all', 1, 0),
      (9, 'https://loremflickr.com/640/480/Mercedes,V-Class,Black/all', 1, 0),
      (10, 'https://loremflickr.com/640/480/Hyundai,Elantra,Blue/all', 1, 0),
      (11, 'https://loremflickr.com/640/480/Toyota,RAV4,White/all', 1, 0),
      (12, 'https://loremflickr.com/640/480/Audi,A6,Grey/all', 1, 0),
      (13, 'https://loremflickr.com/640/480/Ford,F-150,Red/all', 1, 0),
      (14, 'https://loremflickr.com/640/480/Mazda,MX-5,Red/all', 1, 0),
      (15, 'https://loremflickr.com/640/480/LandRover,RangeRover,White/all', 1, 0),
      (16, 'https://loremflickr.com/640/480/Nissan,Qashqai,Black/all', 1, 0),
      (17, 'https://loremflickr.com/640/480/Tesla,ModelS,Red/all', 1, 0),
      (18, 'https://loremflickr.com/640/480/Kia,Sorento,Grey/all', 1, 0),
      (19, 'https://loremflickr.com/640/480/Lexus,ES,Silver/all', 1, 0),
      (20, 'https://loremflickr.com/640/480/Toyota,LandCruiser,White/all', 1, 0),
      (21, 'https://loremflickr.com/640/480/Honda,Fit,Yellow/all', 1, 0),
      (22, 'https://loremflickr.com/640/480/Volvo,S90,Blue/all', 1, 0),
      (23, 'https://loremflickr.com/640/480/Subaru,Outback,Green/all', 1, 0),
      (24, 'https://loremflickr.com/640/480/Porsche,911,Silver/all', 1, 0),
      (25, 'https://loremflickr.com/640/480/BMW,Z4,Black/all', 1, 0),
      (26, 'https://loremflickr.com/640/480/Chevrolet,Malibu,White/all', 1, 0),
      (27, 'https://loremflickr.com/640/480/Honda,Odyssey,Blue/all', 1, 0),
      (28, 'https://loremflickr.com/640/480/Lincoln,Aviator,Black/all', 1, 0),
      (29, 'https://loremflickr.com/640/480/Toyota,Tacoma,Grey/all', 1, 0),
      (30, 'https://loremflickr.com/640/480/Chevrolet,Suburban,Black/all', 1, 0),
      (31, 'https://loremflickr.com/640/480/Mazda,3,Red/all', 1, 0),
      (32, 'https://loremflickr.com/640/480/Hyundai,Tucson,Silver/all', 1, 0),
      (33, 'https://loremflickr.com/640/480/Bentley,FlyingSpur,Green/all', 1, 0),
      (34, 'https://loremflickr.com/640/480/Cadillac,Escalade,White/all', 1, 0),
      (35, 'https://loremflickr.com/640/480/Honda,Accord,Grey/all', 1, 0),
      (36, 'https://loremflickr.com/640/480/Jaguar,XF,Blue/all', 1, 0),
      (37, 'https://loremflickr.com/640/480/Toyota,Yaris,Red/all', 1, 0),
      (38, 'https://loremflickr.com/640/480/Ford,Bronco,Yellow/all', 1, 0),
      (39, 'https://loremflickr.com/640/480/Ford,Mustang,Orange/all', 1, 0),
      (40, 'https://loremflickr.com/640/480/Rolls-Royce,Ghost,Black/all', 1, 0),
      (41, 'https://loremflickr.com/640/480/Volkswagen,Transporter,Silver/all', 1, 0),
      (42, 'https://loremflickr.com/640/480/Ford,Escape,Blue/all', 1, 0),
      (43, 'https://loremflickr.com/640/480/Nissan,Altima,White/all', 1, 0),
      (44, 'https://loremflickr.com/640/480/Audi,A5,Grey/all', 1, 0),
      (45, 'https://loremflickr.com/640/480/LandRover,Defender,Green/all', 1, 0),
      (46, 'https://loremflickr.com/640/480/Maserati,Ghibli,Blue/all', 1, 0),
      (47, 'https://loremflickr.com/640/480/Volvo,XC90,White/all', 1, 0),
      (48, 'https://loremflickr.com/640/480/Jeep,GrandCherokee,Red/all', 1, 0),
      (49, 'https://loremflickr.com/640/480/Lamborghini,Urus,Yellow/all', 1, 0),
      (50, 'https://loremflickr.com/640/480/Mini,Cooper,Green/all', 1, 0),
      (51, 'https://loremflickr.com/640/480/Toyota,Camry,Black/all', 1, 0),
      (52, 'https://loremflickr.com/640/480/Tesla,Model3,White/all', 1, 0),
      (53, 'https://loremflickr.com/640/480/Chevrolet,Colorado,Blue/all', 1, 0),
      (54, 'https://loremflickr.com/640/480/Subaru,Forester,Silver/all', 1, 0),
      (55, 'https://loremflickr.com/640/480/Chevrolet,Camaro,Black/all', 1, 0),
      (56, 'https://loremflickr.com/640/480/Audi,A8,Black/all', 1, 0),
      (57, 'https://loremflickr.com/640/480/Kia,Forte,Grey/all', 1, 0),
      (58, 'https://loremflickr.com/640/480/Kia,Sportage,Orange/all', 1, 0),
      (59, 'https://loremflickr.com/640/480/BMW,X5,White/all', 1, 0),
      (60, 'https://loremflickr.com/640/480/Mercedes,G-Class,Black/all', 1, 0),
      (61, 'https://loremflickr.com/640/480/Ford,Transit,White/all', 1, 0),
      (62, 'https://loremflickr.com/640/480/Mazda,CX-5,Red/all', 1, 0),
      (63, 'https://loremflickr.com/640/480/Hyundai,i30,Blue/all', 1, 0),
      (64, 'https://loremflickr.com/640/480/Bentley,Continental,Blue/all', 1, 0),
      (65, 'https://loremflickr.com/640/480/Dodge,Charger,Black/all', 1, 0),
      (66, 'https://loremflickr.com/640/480/Genesis,G80,Grey/all', 1, 0),
      (67, 'https://loremflickr.com/640/480/Chevrolet,Tahoe,White/all', 1, 0),
      (68, 'https://loremflickr.com/640/480/Ram,1500,Black/all', 1, 0),
      (69, 'https://loremflickr.com/640/480/Volkswagen,Passat,Silver/all', 1, 0),
      (70, 'https://loremflickr.com/640/480/Honda,Civic,Black/all', 1, 0),
      (71, 'https://loremflickr.com/640/480/GMC,Yukon,Black/all', 1, 0),
      (72, 'https://loremflickr.com/640/480/Lexus,LC500,Red/all', 1, 0),
      (73, 'https://loremflickr.com/640/480/Chrysler,300,White/all', 1, 0),
      (74, 'https://loremflickr.com/640/480/AlfaRomeo,Giulia,Red/all', 1, 0),
      (75, 'https://loremflickr.com/640/480/Suzuki,Jimny,Green/all', 1, 0),
      (76, 'https://loremflickr.com/640/480/Toyota,Sienna,Grey/all', 1, 0),
      (77, 'https://loremflickr.com/640/480/Renault,Clio,Red/all', 1, 0),
      (78, 'https://loremflickr.com/640/480/Audi,Q5,Blue/all', 1, 0),
      (79, 'https://loremflickr.com/640/480/Maybach,S580,Black/all', 1, 0),
      (80, 'https://loremflickr.com/640/480/Chevrolet,Corvette,Red/all', 1, 0),
      (81, 'https://loremflickr.com/640/480/Porsche,Cayenne,Black/all', 1, 0),
      (82, 'https://loremflickr.com/640/480/Nissan,Frontier,Silver/all', 1, 0),
      (83, 'https://loremflickr.com/640/480/Subaru,Impreza,Blue/all', 1, 0),
      (84, 'https://loremflickr.com/640/480/Dodge,Durango,Grey/all', 1, 0),
      (85, 'https://loremflickr.com/640/480/Hyundai,Sonata,White/all', 1, 0),
      (86, 'https://loremflickr.com/640/480/Toyota,Venza,Black/all', 1, 0),
      (87, 'https://loremflickr.com/640/480/Rolls-Royce,Cullinan,White/all', 1, 0),
      (88, 'https://loremflickr.com/640/480/BMW,M4,Green/all', 1, 0),
      (89, 'https://loremflickr.com/640/480/Lexus,LS,Black/all', 1, 0),
      (90, 'https://loremflickr.com/640/480/Toyota,4Runner,Grey/all', 1, 0),
      (91, 'https://loremflickr.com/640/480/Honda,HR-V,Blue/all', 1, 0),
      (92, 'https://loremflickr.com/640/480/Mini,Convertible,Yellow/all', 1, 0),
      (93, 'https://loremflickr.com/640/480/Volkswagen,Tiguan,White/all', 1, 0),
      (94, 'https://loremflickr.com/640/480/Peugeot,Traveller,Grey/all', 1, 0),
      (95, 'https://loremflickr.com/640/480/Mercedes,E-Class,Silver/all', 1, 0),
      (96, 'https://loremflickr.com/640/480/Toyota,Supra,Red/all', 1, 0),
      (97, 'https://loremflickr.com/640/480/Volvo,XC60,Blue/all', 1, 0),
      (98, 'https://loremflickr.com/640/480/GMC,Canyon,Red/all', 1, 0),
      (99, 'https://loremflickr.com/640/480/Kia,Optima,White/all', 1, 0),
      (100, 'https://loremflickr.com/640/480/Toyota,Camry,Black/all', 1, 0);
    ''');

    // --- 5. RENTALS TABLE ---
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

    // --- 6. FAVORITS TABLE ---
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
    // No upgrades needed - starting fresh with v1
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
