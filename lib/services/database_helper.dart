import 'package:sqflite/sqflite.dart' as sql;
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static sql.Database? _database;

  DatabaseHelper._init();

  Future<sql.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('cashier_app.db');
    return _database!;
  }

  Future<sql.Database> _initDB(String filePath) async {
    final dbPath = await sql.getDatabasesPath();
    final path = join(dbPath, filePath);

    return await sql.openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(sql.Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        phone TEXT,
        role TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        profileImageUrl TEXT
      )
    ''');

    // Create product_categories table
    await db.execute('''
      CREATE TABLE product_categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT
      )
    ''');

    // Create products table
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        barcode TEXT UNIQUE NOT NULL,
        categoryId TEXT NOT NULL,
        sellingPrice REAL NOT NULL,
        costPrice REAL NOT NULL,
        stock INTEGER NOT NULL DEFAULT 0,
        minStock INTEGER NOT NULL DEFAULT 0,
        imageUrl TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (categoryId) REFERENCES product_categories (id)
      )
    ''');

    // Create customers table
    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT,
        phone TEXT,
        address TEXT,
        loyaltyPoints INTEGER NOT NULL DEFAULT 0,
        totalSpent REAL NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        lastVisit TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Create transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        customerId TEXT,
        subtotal REAL NOT NULL,
        discount REAL NOT NULL DEFAULT 0,
        tax REAL NOT NULL DEFAULT 0,
        total REAL NOT NULL,
        paymentMethod TEXT NOT NULL,
        status TEXT NOT NULL,
        cashierId TEXT,
        createdAt TEXT NOT NULL,
        completedAt TEXT,
        notes TEXT,
        isSynced INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (customerId) REFERENCES customers (id),
        FOREIGN KEY (cashierId) REFERENCES users (id)
      )
    ''');

    // Create transaction_items table
    await db.execute('''
      CREATE TABLE transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transactionId TEXT NOT NULL,
        productId TEXT NOT NULL,
        productName TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unitPrice REAL NOT NULL,
        discount REAL NOT NULL DEFAULT 0,
        total REAL NOT NULL,
        FOREIGN KEY (transactionId) REFERENCES transactions (id),
        FOREIGN KEY (productId) REFERENCES products (id)
      )
    ''');

    // Create stores table
    await db.execute('''
      CREATE TABLE stores (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        address TEXT,
        phone TEXT,
        email TEXT,
        logoUrl TEXT,
        taxRate REAL NOT NULL DEFAULT 0.11,
        currency TEXT NOT NULL DEFAULT 'IDR',
        createdAt TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Insert default store
    await db.insert('stores', {
      'id': 'default_store',
      'name': 'Toko Modern',
      'taxRate': 0.11,
      'currency': 'IDR',
      'createdAt': DateTime.now().toIso8601String(),
      'isActive': 1,
    });

    // Insert default categories
    await db.insert('product_categories', {
      'id': 'general',
      'name': 'Umum',
      'description': 'Kategori umum',
    });
  }

  Future _upgradeDB(sql.Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
  }

  // User operations
  Future<User?> getUser(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await instance.database;
    final maps = await db.query('users');
    return maps.map((map) => User.fromMap(map)).toList();
  }

  Future<int> insertUser(User user) async {
    final db = await instance.database;
    return await db.insert('users', user.toMap());
  }

  Future<int> updateUser(User user) async {
    final db = await instance.database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // Product operations
  Future<Product?> getProduct(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    final db = await instance.database;
    final maps = await db.query(
      'products',
      where: 'barcode = ?',
      whereArgs: [barcode],
    );

    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Product>> getAllProducts() async {
    final db = await instance.database;
    final maps = await db.query('products');
    return maps.map((map) => Product.fromMap(map)).toList();
  }

  Future<List<Product>> getLowStockProducts() async {
    final db = await instance.database;
    final maps = await db.rawQuery('''
      SELECT * FROM products
      WHERE stock <= minStock AND isActive = 1
    ''');
    return maps.map((map) => Product.fromMap(map)).toList();
  }

  Future<int> insertProduct(Product product) async {
    final db = await instance.database;
    return await db.insert('products', product.toMap());
  }

  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> updateProductStock(String productId, int newStock) async {
    final db = await instance.database;
    return await db.update(
      'products',
      {'stock': newStock, 'updatedAt': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  // Transaction operations
  Future<int> insertTransaction(Transaction transaction) async {
    final db = await instance.database;

    // Insert transaction
    await db.insert('transactions', transaction.toMap());

    // Insert transaction items
    for (var item in transaction.items) {
      await db.insert('transaction_items', {
        'transactionId': transaction.id,
        'productId': item.productId,
        'productName': item.productName,
        'quantity': item.quantity,
        'unitPrice': item.unitPrice,
        'discount': item.discount,
        'total': item.total,
      });
    }

    return 1;
  }

  Future<List<Transaction>> getAllTransactions() async {
    final db = await instance.database;
    final maps = await db.query('transactions', orderBy: 'createdAt DESC');

    List<Transaction> transactions = [];
    for (var map in maps) {
      // Get transaction items
      final itemMaps = await db.query(
        'transaction_items',
        where: 'transactionId = ?',
        whereArgs: [map['id']],
      );

      final items = itemMaps.map((itemMap) => TransactionItem.fromMap(itemMap)).toList();

      final transaction = Transaction.fromMap(map);
      transactions.add(transaction.copyWith(items: items));
    }

    return transactions;
  }

  // Customer operations
  Future<Customer?> getCustomer(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Customer.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Customer>> getAllCustomers() async {
    final db = await instance.database;
    final maps = await db.query('customers');
    return maps.map((map) => Customer.fromMap(map)).toList();
  }

  Future<int> insertCustomer(Customer customer) async {
    final db = await instance.database;
    return await db.insert('customers', customer.toMap());
  }

  Future<int> updateCustomer(Customer customer) async {
    final db = await instance.database;
    return await db.update(
      'customers',
      customer.toMap(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  // Store operations
  Future<Store?> getStore(String id) async {
    final db = await instance.database;
    final maps = await db.query(
      'stores',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Store.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateStore(Store store) async {
    final db = await instance.database;
    return await db.update(
      'stores',
      store.toMap(),
      where: 'id = ?',
      whereArgs: [store.id],
    );
  }

  // Category operations
  Future<List<ProductCategory>> getAllCategories() async {
    final db = await instance.database;
    final maps = await db.query('product_categories');
    return maps.map((map) => ProductCategory.fromMap(map)).toList();
  }

  Future<int> insertCategory(ProductCategory category) async {
    final db = await instance.database;
    return await db.insert('product_categories', category.toMap());
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}