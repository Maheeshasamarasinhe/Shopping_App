import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:smart_shopping_list/models/user.dart';
import 'package:smart_shopping_list/models/shopping_list.dart';
import 'package:smart_shopping_list/models/shopping_item.dart';
import 'package:smart_shopping_list/models/category.dart';
import 'package:smart_shopping_list/models/store.dart';
import 'package:smart_shopping_list/models/budget.dart';
import 'package:smart_shopping_list/models/transaction.dart' as app_models;
import 'package:smart_shopping_list/models/notification.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smart_shopping.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        profile_image TEXT,
        created_at TEXT NOT NULL,
        password TEXT
      )
    ''');

    // Shopping lists table
    await db.execute('''
      CREATE TABLE shopping_lists (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        owner_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        status TEXT DEFAULT 'active',
        collaborator_ids TEXT,
        color TEXT,
        icon TEXT,
        FOREIGN KEY (owner_id) REFERENCES users (id)
      )
    ''');

    // Shopping items table
    await db.execute('''
      CREATE TABLE shopping_items (
        id TEXT PRIMARY KEY,
        list_id TEXT NOT NULL,
        name TEXT NOT NULL,
        quantity INTEGER DEFAULT 1,
        unit TEXT,
        estimated_price REAL,
        actual_price REAL,
        is_completed INTEGER DEFAULT 0,
        notes TEXT,
        priority TEXT DEFAULT 'medium',
        category_id TEXT,
        barcode TEXT,
        image_url TEXT,
        added_by TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (list_id) REFERENCES shopping_lists (id),
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');

    // Categories table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        sort_order INTEGER DEFAULT 0
      )
    ''');

    // Stores table
    await db.execute('''
      CREATE TABLE stores (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        address TEXT,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        phone TEXT,
        is_favorite INTEGER DEFAULT 0,
        radius_meters REAL DEFAULT 500
      )
    ''');

    // Budgets table
    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        monthly_limit REAL NOT NULL,
        current_spent REAL DEFAULT 0,
        period_start TEXT NOT NULL,
        period_end TEXT NOT NULL,
        currency TEXT DEFAULT 'USD',
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        list_id TEXT,
        store_id TEXT,
        total_amount REAL NOT NULL,
        date TEXT NOT NULL,
        receipt_image TEXT,
        notes TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (list_id) REFERENCES shopping_lists (id),
        FOREIGN KEY (store_id) REFERENCES stores (id)
      )
    ''');

    // Purchased items table
    await db.execute('''
      CREATE TABLE purchased_items (
        id TEXT PRIMARY KEY,
        transaction_id TEXT NOT NULL,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        category_id TEXT,
        FOREIGN KEY (transaction_id) REFERENCES transactions (id),
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');

    // Notifications table
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        message TEXT NOT NULL,
        title TEXT,
        type TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        related_id TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // Insert default categories
    for (var category in Category.defaultCategories) {
      await db.insert('categories', category.toMap());
    }
  }

  // User CRUD operations
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUser(String id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<int> deleteUser(String id) async {
    final db = await database;
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  // Shopping List CRUD operations
  Future<int> insertShoppingList(ShoppingList list) async {
    final db = await database;
    return await db.insert('shopping_lists', list.toMap());
  }

  Future<List<ShoppingList>> getShoppingLists(String userId) async {
    final db = await database;
    final maps = await db.query(
      'shopping_lists',
      where: 'owner_id = ? OR collaborator_ids LIKE ?',
      whereArgs: [userId, '%$userId%'],
      orderBy: 'updated_at DESC',
    );
    return maps.map((map) => ShoppingList.fromMap(map)).toList();
  }

  Future<ShoppingList?> getShoppingList(String id) async {
    final db = await database;
    final maps = await db.query('shopping_lists', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return ShoppingList.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateShoppingList(ShoppingList list) async {
    final db = await database;
    return await db.update('shopping_lists', list.toMap(), where: 'id = ?', whereArgs: [list.id]);
  }

  Future<int> deleteShoppingList(String id) async {
    final db = await database;
    // Delete all items in the list first
    await db.delete('shopping_items', where: 'list_id = ?', whereArgs: [id]);
    return await db.delete('shopping_lists', where: 'id = ?', whereArgs: [id]);
  }

  // Shopping Item CRUD operations
  Future<int> insertShoppingItem(ShoppingItem item) async {
    final db = await database;
    return await db.insert('shopping_items', item.toMap());
  }

  Future<List<ShoppingItem>> getShoppingItems(String listId) async {
    final db = await database;
    final maps = await db.query(
      'shopping_items',
      where: 'list_id = ?',
      whereArgs: [listId],
      orderBy: 'is_completed ASC, created_at DESC',
    );
    return maps.map((map) => ShoppingItem.fromMap(map)).toList();
  }

  Future<ShoppingItem?> getShoppingItem(String id) async {
    final db = await database;
    final maps = await db.query('shopping_items', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return ShoppingItem.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateShoppingItem(ShoppingItem item) async {
    final db = await database;
    return await db.update('shopping_items', item.toMap(), where: 'id = ?', whereArgs: [item.id]);
  }

  Future<int> deleteShoppingItem(String id) async {
    final db = await database;
    return await db.delete('shopping_items', where: 'id = ?', whereArgs: [id]);
  }

  // Category operations
  Future<List<Category>> getCategories() async {
    final db = await database;
    final maps = await db.query('categories', orderBy: 'sort_order ASC');
    return maps.map((map) => Category.fromMap(map)).toList();
  }

  Future<Category?> getCategory(String id) async {
    final db = await database;
    final maps = await db.query('categories', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Category.fromMap(maps.first);
    }
    return null;
  }

  // Store CRUD operations
  Future<int> insertStore(Store store) async {
    final db = await database;
    return await db.insert('stores', store.toMap());
  }

  Future<List<Store>> getStores() async {
    final db = await database;
    final maps = await db.query('stores', orderBy: 'is_favorite DESC, name ASC');
    return maps.map((map) => Store.fromMap(map)).toList();
  }

  Future<List<Store>> getFavoriteStores() async {
    final db = await database;
    final maps = await db.query('stores', where: 'is_favorite = 1', orderBy: 'name ASC');
    return maps.map((map) => Store.fromMap(map)).toList();
  }

  Future<int> updateStore(Store store) async {
    final db = await database;
    return await db.update('stores', store.toMap(), where: 'id = ?', whereArgs: [store.id]);
  }

  Future<int> deleteStore(String id) async {
    final db = await database;
    return await db.delete('stores', where: 'id = ?', whereArgs: [id]);
  }

  // Budget CRUD operations
  Future<int> insertBudget(Budget budget) async {
    final db = await database;
    return await db.insert('budgets', budget.toMap());
  }

  Future<Budget?> getCurrentBudget(String userId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    final maps = await db.query(
      'budgets',
      where: 'user_id = ? AND period_start <= ? AND period_end >= ?',
      whereArgs: [userId, now, now],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return Budget.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateBudget(Budget budget) async {
    final db = await database;
    return await db.update('budgets', budget.toMap(), where: 'id = ?', whereArgs: [budget.id]);
  }

  // Transaction CRUD operations
  Future<int> insertTransaction(app_models.Transaction transaction) async {
    final db = await database;
    final result = await db.insert('transactions', transaction.toMap());
    
    // Insert purchased items
    for (var item in transaction.items) {
      await db.insert('purchased_items', item.toMap());
    }
    
    return result;
  }

  Future<List<app_models.Transaction>> getTransactions(String userId, {int? limit}) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
      limit: limit,
    );
    
    List<app_models.Transaction> transactions = [];
    for (var map in maps) {
      final items = await getPurchasedItems(map['id'] as String);
      transactions.add(app_models.Transaction.fromMap(map, items: items));
    }
    return transactions;
  }

  Future<List<app_models.PurchasedItem>> getPurchasedItems(String transactionId) async {
    final db = await database;
    final maps = await db.query(
      'purchased_items',
      where: 'transaction_id = ?',
      whereArgs: [transactionId],
    );
    return maps.map((map) => app_models.PurchasedItem.fromMap(map)).toList();
  }

  // Notification CRUD operations
  Future<int> insertNotification(AppNotification notification) async {
    final db = await database;
    return await db.insert('notifications', notification.toMap());
  }

  Future<List<AppNotification>> getNotifications(String userId, {bool unreadOnly = false}) async {
    final db = await database;
    String? where = 'user_id = ?';
    List<dynamic> whereArgs = [userId];
    
    if (unreadOnly) {
      where += ' AND is_read = 0';
    }
    
    final maps = await db.query(
      'notifications',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => AppNotification.fromMap(map)).toList();
  }

  Future<int> markNotificationAsRead(String id) async {
    final db = await database;
    return await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteNotification(String id) async {
    final db = await database;
    return await db.delete('notifications', where: 'id = ?', whereArgs: [id]);
  }

  // Statistics queries
  Future<Map<String, dynamic>> getListStatistics(String listId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        COUNT(*) as total_items,
        SUM(CASE WHEN is_completed = 1 THEN 1 ELSE 0 END) as completed_items,
        SUM(COALESCE(estimated_price, 0) * quantity) as estimated_total,
        SUM(CASE WHEN is_completed = 1 THEN COALESCE(actual_price, estimated_price, 0) * quantity ELSE 0 END) as actual_total
      FROM shopping_items
      WHERE list_id = ?
    ''', [listId]);
    
    return result.first;
  }

  Future<Map<String, double>> getSpendingByCategory(String userId, DateTime startDate, DateTime endDate) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        c.name as category_name,
        SUM(pi.price * pi.quantity) as total
      FROM purchased_items pi
      JOIN transactions t ON pi.transaction_id = t.id
      LEFT JOIN categories c ON pi.category_id = c.id
      WHERE t.user_id = ? AND t.date BETWEEN ? AND ?
      GROUP BY pi.category_id
    ''', [userId, startDate.toIso8601String(), endDate.toIso8601String()]);
    
    Map<String, double> spending = {};
    for (var row in result) {
      spending[row['category_name'] as String? ?? 'Other'] = (row['total'] as num?)?.toDouble() ?? 0;
    }
    return spending;
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
