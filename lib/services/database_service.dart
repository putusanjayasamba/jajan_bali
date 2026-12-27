import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Pembuka database SQLite tunggal untuk seluruh aplikasi.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'jajan_bali_po.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price INTEGER NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        active INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_name TEXT NOT NULL,
        phone TEXT NOT NULL,
        pickup_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        total INTEGER NOT NULL,
        dp_amount INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        unit_price INTEGER NOT NULL,
        qty INTEGER NOT NULL,
        line_total INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        amount INTEGER NOT NULL,
        paid_at TEXT NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX idx_orders_pickup ON orders (pickup_date)');

    // Data awal contoh (harga hanya contoh, silakan ubah lewat menu Katalog).
    final batch = db.batch();
    const seed = [
      ['Klepon', 3500, 'Bola ketan isi gula merah, balut kelapa parut'],
      ['Jaje Laklak', 4000, 'Kue mangkuk hijau, siram gula merah dan kelapa'],
      ['Pisang Rai', 4500, 'Pisang kukus dibalut adonan tepung hijau'],
      ['Jaje Uli', 3000, 'Ketan pulut dipadatkan, disajikan dengan parutan kelapa'],
      ['Dadar Gulung', 3500, 'Dadar pandan isi kelapa dan gula merah'],
      ['Bantal', 4000, 'Kue ketan kukus isi kacang, dibungkus daun pisang'],
    ];
    for (final s in seed) {
      batch.insert('products', {
        'name': s[0],
        'price': s[1],
        'description': s[2],
        'active': 1,
      });
    }
    await batch.commit(noResult: true);
  }
}
