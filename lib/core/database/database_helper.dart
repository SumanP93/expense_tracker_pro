import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io'; // ← ADD THIS

class DatabaseHelper {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    String path;

    // Handle different platforms
    if (Platform.isWindows || Platform.isLinux) {
      // For desktop platforms, use application documents directory
      final databasesPath = await getDatabasesPath();
      path = join(databasesPath, 'expense_tracker.db');
    } else {
      // For mobile platforms
      path = join(await getDatabasesPath(), 'expense_tracker.db');
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        // Transactions table
        await db.execute(
          'CREATE TABLE transactions ('
          'id TEXT PRIMARY KEY, '
          'amount REAL NOT NULL, '
          'category TEXT NOT NULL, '
          'type TEXT NOT NULL, '
          'date TEXT NOT NULL, '
          'note TEXT, '
          'receipt TEXT, '
          'tags TEXT, '
          'accountId TEXT, '
          'isRecurring INTEGER DEFAULT 0, '
          'recurringInterval TEXT, '
          'createdAt TEXT NOT NULL)',
        );

        // Create indexes for better performance
        await db.execute('CREATE INDEX idx_date ON transactions(date)');
        await db.execute('CREATE INDEX idx_category ON transactions(category)');
        await db.execute('CREATE INDEX idx_type ON transactions(type)');

        // Budgets table
        await db.execute(
          'CREATE TABLE budgets ('
          'id TEXT PRIMARY KEY, '
          'category TEXT NOT NULL, '
          'limitAmount REAL NOT NULL, '
          'period TEXT NOT NULL, '
          'spent REAL DEFAULT 0, '
          'startDate TEXT NOT NULL, '
          'endDate TEXT NOT NULL, '
          'alertThreshold REAL DEFAULT 0.8, '
          'createdAt TEXT NOT NULL)',
        );

        // Categories table
        await db.execute(
          'CREATE TABLE categories ('
          'id TEXT PRIMARY KEY, '
          'name TEXT NOT NULL, '
          'icon TEXT NOT NULL, '
          'color TEXT NOT NULL, '
          'isCustom INTEGER DEFAULT 0, '
          'createdAt TEXT NOT NULL)',
        );

        // Accounts table
        await db.execute(
          'CREATE TABLE accounts ('
          'id TEXT PRIMARY KEY, '
          'name TEXT NOT NULL, '
          'balance REAL NOT NULL, '
          'type TEXT NOT NULL, '
          'currency TEXT DEFAULT \'INR\', '
          'createdAt TEXT NOT NULL)',
        );

        // Insert default data
        await _insertDefaultCategories(db);
        await db.insert('accounts', {
          'id': 'default',
          'name': 'Cash',
          'balance': 0.0,
          'type': 'cash',
          'currency': 'INR',
          'createdAt': DateTime.now().toIso8601String(),
        });
      },
    );
  }

  Future<void> _insertDefaultCategories(Database db) async {
    final defaultCategories = [
      {'name': 'Food', 'icon': '🍔', 'color': 'FF4CAF50'},
      {'name': 'Transport', 'icon': '🚗', 'color': 'FF2196F3'},
      {'name': 'Entertainment', 'icon': '🎬', 'color': 'FFE91E63'},
      {'name': 'Bills', 'icon': '📱', 'color': 'FFFF9800'},
      {'name': 'Shopping', 'icon': '🛍️', 'color': 'FF9C27B0'},
      {'name': 'Healthcare', 'icon': '⚕️', 'color': 'FFF44336'},
      {'name': 'Education', 'icon': '📚', 'color': 'FF3F51B5'},
      {'name': 'Salary', 'icon': '💰', 'color': 'FF4CAF50'},
      {'name': 'Business', 'icon': '💼', 'color': 'FF607D8B'},
      {'name': 'Others', 'icon': '📦', 'color': 'FF9E9E9E'},
    ];

    for (var category in defaultCategories) {
      await db.insert('categories', {
        'id': category['name']!.toLowerCase(),
        'name': category['name'],
        'icon': category['icon'],
        'color': category['color'],
        'isCustom': 0,
        'createdAt': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
  }
}
