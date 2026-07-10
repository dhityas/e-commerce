import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const String databaseName = 'tidiart.db';
  static const int databaseVersion = 1;

  Database? _database;

  Future<Database> get database async {
    _database ??= await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final basePath = await getDatabasesPath();
    final dbPath = path.join(basePath, databaseName);

    return openDatabase(
      dbPath,
      version: databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        await _ensureSchema(db);
      },
      onOpen: (db) async {
        await _ensureSchema(db);
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _ensureSchema(db);
  }

  Future<void> _ensureSchema(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS auth_session (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        user_id INTEGER NOT NULL,
        logged_in_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS cart_items (
        product_id TEXT PRIMARY KEY,
        product_json TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        notes TEXT,
        updated_at TEXT NOT NULL
      )
    ''');
    await _ensureColumnExists(db, 'cart_items', 'notes', 'TEXT');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_code TEXT NOT NULL UNIQUE,
        total_amount REAL NOT NULL,
        payment_method TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id TEXT NOT NULL,
        product_json TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        price REAL NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS order_metadata (
        order_id INTEGER PRIMARY KEY,
        shipping_address TEXT NOT NULL,
        shipping_method TEXT NOT NULL,
        shipping_eta TEXT NOT NULL,
        shipping_fee REAL NOT NULL,
        packing_fee REAL NOT NULL,
        insurance_fee REAL NOT NULL,
        order_note TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS order_item_notes (
        order_id INTEGER NOT NULL,
        product_id TEXT NOT NULL,
        note TEXT NOT NULL,
        PRIMARY KEY(order_id, product_id),
        FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS order_status_flags (
        order_id INTEGER PRIMARY KEY,
        delivered_confirmed_at TEXT,
        FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_order_metadata_order_id ON order_metadata(order_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_order_item_notes_order_id ON order_item_notes(order_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_order_status_flags_order_id ON order_status_flags(order_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_cart_items_updated_at ON cart_items(updated_at)',
    );

    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_app_settings_updated_at ON app_settings(updated_at)',
    );
  }

  Future<void> _ensureColumnExists(
    Database db,
    String tableName,
    String columnName,
    String columnDefinition,
  ) async {
    final columnRows = await db.rawQuery('PRAGMA table_info($tableName)');
    final hasColumn = columnRows.any((row) => row['name'] == columnName);
    if (hasColumn) {
      return;
    }
    await db.execute(
      'ALTER TABLE $tableName ADD COLUMN $columnName $columnDefinition',
    );
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});
