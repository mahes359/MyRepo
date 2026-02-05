import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  // INITIALIZE DATABASE
  static Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'tailor.db');

    return openDatabase(
      path,
      version: 3,
      onCreate: (database, _) async {
        // CUSTOMERS
        await database.execute('''
          CREATE TABLE customers(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            phone TEXT,
            address TEXT
          )
        ''');

        // ORDERS
        await database.execute('''
          CREATE TABLE orders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_id INTEGER,
            dress_type TEXT,
            age_group TEXT,
            price REAL,
            worker_id INTEGER,
            worker_name TEXT,
            order_created_at TEXT,
            start_stitching_date TEXT,
            delivery_date TEXT,
            status TEXT,
            image_path TEXT,
            price_details TEXT,
            gst_percent REAL,
            total_price REAL
          )
        ''');

        // DRESS TYPES
        await database.execute('''
          CREATE TABLE dress_types(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT
          )
        ''');

        // AGE GROUPS
        await database.execute('''
          CREATE TABLE age_groups(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT
          )
        ''');

        // MEASUREMENT FIELDS
        await database.execute('''
          CREATE TABLE measurement_fields(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            dress_type TEXT,
            age_group TEXT,
            field_name TEXT
          )
        ''');

        // MEASUREMENT VALUES
        await database.execute('''
          CREATE TABLE measurements(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id INTEGER,
            field_name TEXT,
            value TEXT
          )
        ''');

        // USERS
        await database.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT,
            password TEXT,
            role TEXT
          )
        ''');

        // SEED USERS
        await database.insert('users',
            {'username': 'admin', 'password': 'admin123', 'role': 'admin'});

        await database.insert('users',
            {'username': 'worker1', 'password': 'worker123', 'role': 'worker'});

        await database.insert('users', {
          'username': 'customer1',
          'password': 'customer123',
          'role': 'customer'
        });

        // OTP TABLE
        await database.execute('''
          CREATE TABLE otp_store(
            phone TEXT PRIMARY KEY,
            otp TEXT,
            created_at INTEGER
          )
        ''');
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 3) {
          await db.execute("ALTER TABLE orders ADD COLUMN image_path TEXT;");
          await db.execute("ALTER TABLE orders ADD COLUMN price_details TEXT;");
          await db.execute("ALTER TABLE orders ADD COLUMN total_price REAL;");
          await db.execute("ALTER TABLE orders ADD COLUMN gst_percent REAL;");
        }
      },
    );
  }

  // ================== LOGIN & USERS ==================
  static Future<Map<String, dynamic>?> login(String u, String p) async {
    final database = await db;
    final res = await database.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [u, p],
    );
    return res.isNotEmpty ? res.first : null;
  }

  static Future<List<Map<String, dynamic>>> getWorkers() async {
    final dbClient = await db;
    return dbClient.query('users', where: 'role = ?', whereArgs: ['worker']);
  }

  static Future<List<Map<String, dynamic>>> getWorkersWithAdmin() async {
    final dbClient = await db;
    return dbClient.rawQuery('''
      SELECT id, username 
      FROM users
      WHERE role = 'worker' OR role = 'admin'
    ''');
  }

  // ================== CUSTOMERS ==================
  static Future<List<Map<String, dynamic>>> getCustomers() async {
    final database = await db;
    return database.query('customers', orderBy: 'id DESC');
  }

  static Future<void> addCustomer(Map<String, dynamic> data) async {
    final database = await db;
    await database.insert('customers', data);
  }

  static Future<void> deleteCustomer(int id) async {
    final database = await db;
    await database.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  // ================== ORDERS ==================
  static Future<void> addOrder(Map<String, dynamic> data) async {
    final database = await db;
    await database.insert('orders', data);
  }

  static Future<List<Map<String, dynamic>>> getOrders() async {
    final dbClient = await db;
    return dbClient.rawQuery('''
      SELECT orders.*, customers.name AS customer_name, customers.phone, customers.address
      FROM orders
      JOIN customers ON customers.id = orders.customer_id
      ORDER BY orders.id DESC
    ''');
  }

  static Future<void> deleteOrder(int id) async {
    final database = await db;
    await database.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> updateOrderStatus(int id, String status) async {
    final database = await db;
    await database.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Add stitching price fields dynamically

  static Future<void> updateOrderPriceDynamic(
    int id,
    String detailsJson,
    double total,
    double gstPercent,
  ) async {
    final dbClient = await db;
    await dbClient.update(
      'orders',
      {
        'price_details': detailsJson,
        'total_price': total,
        'gst_percent': gstPercent,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ================== MEASUREMENTS ==================
  static Future<List<Map<String, dynamic>>> getMeasurementFields(
      String dress, String age) async {
    final database = await db;
    return database.query(
      'measurement_fields',
      where: 'dress_type = ? AND age_group = ?',
      whereArgs: [dress, age],
    );
  }

  static Future<Map<String, String>> getMeasurements(int orderId) async {
    final dbClient = await db;
    final rows = await dbClient.query(
      'measurements',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    return {
      for (var r in rows)
        (r['field_name'] ?? '').toString(): (r['value'] ?? '').toString()
    };
  }

  static Future<void> saveMeasurements(
      int orderId, Map<String, String> map) async {
    final dbClient = await db;

    await dbClient.delete(
      'measurements',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );

    for (var e in map.entries) {
      await dbClient.insert('measurements', {
        'order_id': orderId,
        'field_name': e.key,
        'value': e.value,
      });
    }
  }

  // ================= USERS =================
  static Future<void> addUser(
      String username, String password, String role) async {
    final database = await db;
    await database.insert('users', {
      'username': username,
      'password': password,
      'role': role,
    });
  }

  // ================= AGE GROUPS =================
  static Future<void> addAgeGroup(String name) async {
    final database = await db;
    await database.insert('age_groups', {'name': name});
  }

  static Future<void> deleteAgeGroup(int id) async {
    final database = await db;
    await database.delete('age_groups', where: 'id = ?', whereArgs: [id]);
  }

  // ================= DRESS TYPES =================
  static Future<void> addDressType(String name) async {
    final database = await db;
    await database.insert('dress_types', {'name': name});
  }

  static Future<void> deleteDressType(int id) async {
    final database = await db;
    await database.delete('dress_types', where: 'id = ?', whereArgs: [id]);
  }

// ================ MEASUREMENT FIELD SETTINGS =================
  static Future<void> addMeasurementField({
    required String dressType,
    required String ageGroup,
    required String fieldName,
  }) async {
    final database = await db;
    await database.insert('measurement_fields', {
      'dress_type': dressType,
      'age_group': ageGroup,
      'field_name': fieldName,
    });
  }

  // ================== DRESS TYPES & AGE GROUPS ==================
  static Future<List<Map<String, dynamic>>> getDressTypes() async {
    final database = await db;
    return database.query('dress_types');
  }

  static Future<List<Map<String, dynamic>>> getAgeGroups() async {
    final database = await db;
    return database.query('age_groups');
  }

  // ================== DASHBOARD ==================
  static Future<List<Map<String, dynamic>>> getMonthlyRevenue() async {
    final dbClient = await db;
    return dbClient.rawQuery('''
    SELECT strftime('%m', delivery_date) AS month,
           SUM(total_price) AS total
    FROM orders
    WHERE delivery_date IS NOT NULL
    GROUP BY month
    ORDER BY month
  ''');
  }

  static Future<List<Map<String, dynamic>>> getMonthlyOrders() async {
    final dbClient = await db;
    return dbClient.rawQuery('''
      SELECT strftime('%m', delivery_date) AS month, SUM(total_price) AS total
      FROM orders
      GROUP BY month
      ORDER BY month
    ''');
  }

  static Future<List<Map<String, dynamic>>> getWorkerPerformance() async {
    final dbClient = await db;
    return dbClient.rawQuery('''
      SELECT worker_name, COUNT(*) AS total,
             SUM(CASE WHEN status = 'Delivered' THEN 1 ELSE 0 END) AS delivered
      FROM orders
      WHERE worker_name != '' AND worker_name IS NOT NULL
      GROUP BY worker_name
    ''');
  }

  static Future<Map<String, dynamic>?> getOrderById(int id) async {
    final dbClient = await db;
    final res = await dbClient.rawQuery('''
    SELECT orders.*, customers.name AS customer_name, customers.phone, customers.address
    FROM orders
    JOIN customers ON customers.id = orders.customer_id
    WHERE orders.id = ?
  ''', [id]);

    return res.isNotEmpty ? res.first : null;
  }
}
