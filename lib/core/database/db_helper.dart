import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('mobile_pos.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Food Items Table
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        category TEXT NOT NULL,
        image_path TEXT
      )
    ''');

    // 2. Tables Table
    await db.execute('''
      CREATE TABLE restaurant_tables (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        number TEXT NOT NULL UNIQUE,
        status TEXT NOT NULL,
        current_order_id INTEGER
      )
    ''');

    // 3. Sales Orders Table
    await db.execute('''
      CREATE TABLE sales_orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        table_id INTEGER NOT NULL,
        table_number TEXT NOT NULL,
        total REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // 4. Order Items Table
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        food_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        qty INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES sales_orders (id) ON DELETE CASCADE
      )
    ''');

    // Seed default sample data
    await _seedDefaultData(db);
  }

  Future<void> _seedDefaultData(Database db) async {
    // Default Tables (Table 01 to Table 06)
    final defaultTables = ['01', '02', '03', '04', '05', '06'];
    for (var num in defaultTables) {
      await db.insert('restaurant_tables', {
        'number': num,
        'status': 'available',
        'current_order_id': null,
      });
    }

    // Default Khmer Menu Items
    final defaultFoodItems = [
      {'name': 'ស៊ុបគោជុំពិសេស', 'price': 14.50, 'category': 'ស៊ុប (Soup)', 'image_path': ''},
      {'name': 'ស៊ុបកន្ទុយគោ', 'price': 8.00, 'category': 'ស៊ុប (Soup)', 'image_path': ''},
      {'name': 'សាច់គោអាំងទឹកប្រហុក', 'price': 8.50, 'category': 'សាច់អាំង (Grilled Meat)', 'image_path': ''},
      {'name': 'សាច់គោបន្ទះអាំង', 'price': 9.00, 'category': 'សាច់អាំង (Grilled Meat)', 'image_path': ''},
      {'name': 'ឆ្អឹងជំនីគោអាំង', 'price': 11.00, 'category': 'សាច់អាំង (Grilled Meat)', 'image_path': ''},
      {'name': 'ស្រាបៀរ Anchor (កំប៉ុង)', 'price': 1.25, 'category': 'ភេសជ្ជៈ (Beverages)', 'image_path': ''},
      {'name': 'ទឹកក្រូច Coca Cola', 'price': 1.00, 'category': 'ភេសជ្ជៈ (Beverages)', 'image_path': ''},
      {'name': 'បាយស', 'price': 0.75, 'category': 'ម្ហូបបន្ថែម (Extra Dishes)', 'image_path': ''},
      {'name': 'ទឹកប្រហុកបន្ថែម', 'price': 1.00, 'category': 'ម្ហូបបន្ថែម (Extra Dishes)', 'image_path': ''},
    ];

    for (var item in defaultFoodItems) {
      await db.insert('food_items', item);
    }
  }
}
