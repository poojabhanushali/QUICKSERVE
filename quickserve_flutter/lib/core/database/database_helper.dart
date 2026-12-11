import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';
import '../utils/date_utils.dart';

class DatabaseInitializationException implements Exception {
  final String message;
  const DatabaseInitializationException(this.message);

  @override
  String toString() => message;
}

class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;
  Future<Database>? _openingFuture;

  /// Creates an isolated helper instance for unit/widget/integration tests.
  DatabaseHelper.testable();

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    if (_openingFuture != null) {
      return _openingFuture!;
    }
    _openingFuture = _initDatabase();
    try {
      _database = await _openingFuture!;
      return _database!;
    } catch (e) {
      _openingFuture = null;
      throw DatabaseInitializationException(
        'Unable to initialize local QuickServe database: $e',
      );
    }
  }

  /// Opens a specific database path (used by tests with inMemoryDatabasePath or temp files).
  Future<Database> initWithPath(String path) async {
    _database = await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, AppConstants.databaseName);
    return openDatabase(
      fullPath,
      version: AppConstants.databaseVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        price INTEGER NOT NULL,
        duration_minutes INTEGER NOT NULL,
        image_asset TEXT NOT NULL,
        is_featured INTEGER NOT NULL DEFAULT 0,
        is_popular INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE time_slots (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE bookings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        booking_reference TEXT NOT NULL UNIQUE,
        service_id INTEGER NOT NULL,
        service_name_snapshot TEXT NOT NULL,
        booking_date TEXT NOT NULL,
        time_slot_id INTEGER NOT NULL,
        start_time_snapshot TEXT NOT NULL,
        end_time_snapshot TEXT NOT NULL,
        price_snapshot INTEGER NOT NULL,
        duration_snapshot INTEGER NOT NULL,
        status TEXT NOT NULL,
        notes TEXT,
        is_demo INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        cancelled_at TEXT,
        FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE RESTRICT,
        FOREIGN KEY (time_slot_id) REFERENCES time_slots(id) ON DELETE RESTRICT
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_services_category ON services(category)',
    );
    await db.execute(
      'CREATE INDEX idx_bookings_date_slot_status ON bookings(booking_date, time_slot_id, status)',
    );
    await db.execute(
      'CREATE INDEX idx_bookings_status ON bookings(status)',
    );
    await db.execute(
      'CREATE INDEX idx_bookings_reference ON bookings(booking_reference)',
    );
    await db.execute('''
      CREATE UNIQUE INDEX idx_unique_active_booking_slot
      ON bookings(booking_date, time_slot_id)
      WHERE status = 'Upcoming'
    ''');

    await _seedInitialData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future schema migrations preserve existing user-created records.
  }

  Future<void> _seedInitialData(Database db) async {
    // onCreate already runs inside a database transaction managed by sqflite.
    // Starting a nested transaction here would deadlock the database lock.
    await _seedServicesIfEmpty(db);
    await _seedTimeSlotsIfEmpty(db);
    await _seedDemoBookingsIfEmpty(db);
  }

  Future<void> _seedServicesIfEmpty(DatabaseExecutor txn) async {
    final countResult =
        await txn.rawQuery('SELECT COUNT(*) AS cnt FROM services');
    final count = Sqflite.firstIntValue(countResult) ?? 0;
    if (count > 0) return;

    final nowIso = DateTime.now().toIso8601String();
    final services = [
      {
        'name': 'Home Cleaning',
        'category': 'Cleaning',
        'description':
            'Comprehensive living room, bedroom, kitchen surface sanitization, floor mopping, and dust removal using eco-safe agents.',
        'price': 499,
        'duration_minutes': 120,
        'image_asset': 'assets/images/service_home_cleaning.jpg',
        'is_featured': 1,
        'is_popular': 1,
        'is_active': 1,
        'created_at': nowIso,
        'updated_at': nowIso,
      },
      {
        'name': 'AC Repair',
        'category': 'Appliances & HVAC',
        'description':
            'Complete split and window AC diagnostic, coil & filter jet cleaning, airflow calibration, and cooling pressure check.',
        'price': 799,
        'duration_minutes': 90,
        'image_asset': 'assets/images/service_ac_repair.jpg',
        'is_featured': 1,
        'is_popular': 1,
        'is_active': 1,
        'created_at': nowIso,
        'updated_at': nowIso,
      },
      {
        'name': 'Plumbing',
        'category': 'Plumbing',
        'description':
            'Leak resolution, faucet and mixer replacement, trap clearing, and water line pressure inspection by certified technicians.',
        'price': 399,
        'duration_minutes': 60,
        'image_asset': 'assets/images/service_plumbing.jpg',
        'is_featured': 0,
        'is_popular': 1,
        'is_active': 1,
        'created_at': nowIso,
        'updated_at': nowIso,
      },
      {
        'name': 'Electrical Repair',
        'category': 'Electrical',
        'description':
            'Switchboard troubleshooting, MCB circuit inspection, ceiling fan fitting, and recessed LED fixture installation.',
        'price': 599,
        'duration_minutes': 75,
        'image_asset': 'assets/images/service_electrical.jpg',
        'is_featured': 1,
        'is_popular': 0,
        'is_active': 1,
        'created_at': nowIso,
        'updated_at': nowIso,
      },
      {
        'name': 'Painting',
        'category': 'Painting',
        'description':
            'Precision interior accent wall painting, surface putty touch-up, primer coat, and clean low-VOC matte finish.',
        'price': 1499,
        'duration_minutes': 240,
        'image_asset': 'assets/images/service_painting.jpg',
        'is_featured': 1,
        'is_popular': 0,
        'is_active': 1,
        'created_at': nowIso,
        'updated_at': nowIso,
      },
      {
        'name': 'Appliance Repair',
        'category': 'Appliances & HVAC',
        'description':
            'Diagnostic servicing for front-load washing machines, frost-free refrigerators, and microwave ovens with genuine spares.',
        'price': 699,
        'duration_minutes': 90,
        'image_asset': 'assets/images/service_appliance.jpg',
        'is_featured': 0,
        'is_popular': 1,
        'is_active': 1,
        'created_at': nowIso,
        'updated_at': nowIso,
      },
      {
        'name': 'Bathroom Cleaning',
        'category': 'Cleaning',
        'description':
            'Hard-water descaling for tiles, glass partitions, chrome fixtures, exhaust vent cleaning, and deep floor disinfection.',
        'price': 349,
        'duration_minutes': 60,
        'image_asset': 'custom:bathroom',
        'is_featured': 0,
        'is_popular': 1,
        'is_active': 1,
        'created_at': nowIso,
        'updated_at': nowIso,
      },
    ];

    for (final service in services) {
      await txn.insert('services', service);
    }
  }

  Future<void> _seedTimeSlotsIfEmpty(DatabaseExecutor txn) async {
    final countResult =
        await txn.rawQuery('SELECT COUNT(*) AS cnt FROM time_slots');
    final count = Sqflite.firstIntValue(countResult) ?? 0;
    if (count > 0) return;

    const slots = [
      {'start_time': '09:00 AM', 'end_time': '10:00 AM', 'sort_order': 1},
      {'start_time': '10:00 AM', 'end_time': '11:00 AM', 'sort_order': 2},
      {'start_time': '11:00 AM', 'end_time': '12:00 PM', 'sort_order': 3},
      {'start_time': '12:00 PM', 'end_time': '01:00 PM', 'sort_order': 4},
      {'start_time': '02:00 PM', 'end_time': '03:00 PM', 'sort_order': 5},
      {'start_time': '03:00 PM', 'end_time': '04:00 PM', 'sort_order': 6},
      {'start_time': '04:00 PM', 'end_time': '05:00 PM', 'sort_order': 7},
    ];

    for (final slot in slots) {
      await txn.insert('time_slots', {
        'start_time': slot['start_time'],
        'end_time': slot['end_time'],
        'sort_order': slot['sort_order'],
        'is_active': 1,
      });
    }
  }

  Future<void> _seedDemoBookingsIfEmpty(DatabaseExecutor txn) async {
    final countResult =
        await txn.rawQuery('SELECT COUNT(*) AS cnt FROM bookings');
    final count = Sqflite.firstIntValue(countResult) ?? 0;
    if (count > 0) return;

    await _insertDemoBookings(txn);
  }

  Future<void> _insertDemoBookings(DatabaseExecutor txn) async {
    final services = await txn.query('services', orderBy: 'id ASC');
    final slots = await txn.query('time_slots', orderBy: 'sort_order ASC');
    if (services.length < 7 || slots.length < 7) return;

    final now = DateTime.now();
    final today = BookingDateUtils.dateOnly(now);
    final nowIso = now.toIso8601String();

    String offsetDate(int days) =>
        BookingDateUtils.toStorageDate(today.add(Duration(days: days)));

    Map<String, dynamic> buildRow({
      required String ref,
      required Map<String, dynamic> service,
      required String date,
      required Map<String, dynamic> slot,
      required String status,
      String? notes,
      String? cancelledAt,
    }) {
      return {
        'booking_reference': ref,
        'service_id': service['id'],
        'service_name_snapshot': service['name'],
        'booking_date': date,
        'time_slot_id': slot['id'],
        'start_time_snapshot': slot['start_time'],
        'end_time_snapshot': slot['end_time'],
        'price_snapshot': service['price'],
        'duration_snapshot': service['duration_minutes'],
        'status': status,
        'notes': notes,
        'is_demo': 1,
        'created_at': nowIso,
        'updated_at': nowIso,
        'cancelled_at': cancelledAt,
      };
    }

    final demoRows = [
      buildRow(
        ref: 'QS-DEMO-1001',
        service: services[0], // Home Cleaning
        date: offsetDate(-12),
        slot: slots[0], // 09:00 AM - 10:00 AM
        status: AppConstants.statusCompleted,
        notes: 'Demo completed living room and kitchen deep clean.',
      ),
      buildRow(
        ref: 'QS-DEMO-1002',
        service: services[1], // AC Repair
        date: offsetDate(-5),
        slot: slots[2], // 11:00 AM - 12:00 PM
        status: AppConstants.statusCompleted,
        notes: 'Demo completed bedroom split AC filter & coil service.',
      ),
      buildRow(
        ref: 'QS-DEMO-1003',
        service: services[2], // Plumbing
        date: offsetDate(-2),
        slot: slots[4], // 02:00 PM - 03:00 PM
        status: AppConstants.statusCancelled,
        notes: 'Demo cancelled kitchen tap inspection.',
        cancelledAt: nowIso,
      ),
      buildRow(
        ref: 'QS-DEMO-1004',
        service: services[5], // Appliance Repair
        date: offsetDate(
            1), // Tomorrow 02:00 PM - 03:00 PM (demonstrates occupied slot)
        slot: slots[4],
        status: AppConstants.statusUpcoming,
        notes: 'Demo upcoming washing machine drum check.',
      ),
      buildRow(
        ref: 'QS-DEMO-1005',
        service: services[3], // Electrical Repair
        date: offsetDate(3),
        slot: slots[5], // 03:00 PM - 04:00 PM
        status: AppConstants.statusUpcoming,
        notes: 'Demo upcoming smart switchboard inspection.',
      ),
      buildRow(
        ref: 'QS-DEMO-1006',
        service: services[6], // Bathroom Cleaning
        date: offsetDate(5),
        slot: slots[6], // 04:00 PM - 05:00 PM
        status: AppConstants.statusUpcoming,
        notes: 'Demo upcoming tile descaling & sanitization.',
      ),
    ];

    for (final row in demoRows) {
      await txn.insert('bookings', row);
    }
  }

  /// Removes only demo-flagged bookings while keeping user-created records intact.
  Future<int> clearDemoBookings() async {
    final db = await database;
    return db.delete('bookings', where: 'is_demo = ?', whereArgs: [1]);
  }

  /// Restores the database to a clean demo environment upon explicit user confirmation.
  Future<void> resetDemoEnvironment() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('bookings');
      await _seedServicesIfEmpty(txn);
      await _seedTimeSlotsIfEmpty(txn);
      await _insertDemoBookings(txn);
    });
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
    }
    _database = null;
    _openingFuture = null;
  }
}
