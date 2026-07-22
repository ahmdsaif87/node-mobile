import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init() {
    if (!kIsWeb) {
      sqfliteFfiInit();
    }
  }

  bool get isAvailable => !kIsWeb;

  Future<Database> get database async {
    if (!isAvailable) throw UnsupportedError('SQLite not supported on web');
    if (_database != null) return _database!;
    _database = await _initDB('node.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, filePath);
    return await databaseFactoryFfi.openDatabase(path, options: OpenDatabaseOptions(version: 1, onCreate: _createDB));
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''CREATE TABLE cart_items (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      product_id INTEGER NOT NULL,
      nama TEXT NOT NULL,
      harga REAL NOT NULL,
      qty INTEGER NOT NULL DEFAULT 1,
      gambar_url TEXT DEFAULT ''
    )''');
    await db.execute('''CREATE TABLE local_products (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL,
      harga REAL NOT NULL,
      deskripsi TEXT DEFAULT '',
      gambar_url TEXT DEFAULT '',
      kategori TEXT DEFAULT '',
      stok INTEGER NOT NULL DEFAULT 0,
      last_synced INTEGER NOT NULL DEFAULT 0
    )''');
  }

  Future<int> insertCartItem(Map<String, dynamic> item) async {
    final db = await database;
    return await db.insert('cart_items', item);
  }

  Future<List<Map<String, dynamic>>> getCartItems() async {
    final db = await database;
    return await db.query('cart_items', orderBy: 'id DESC');
  }

  Future<int> updateCartItem(int id, int qty) async {
    final db = await database;
    return await db.update('cart_items', {'qty': qty}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCartItem(int id) async {
    final db = await database;
    return await db.delete('cart_items', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clearCart() async {
    final db = await database;
    return await db.delete('cart_items');
  }

  Future<void> cacheProducts(List<Map<String, dynamic>> products) async {
    final db = await database;
    await db.delete('local_products');
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final p in products) {
      await db.insert('local_products', {
        'nama': p['nama'] ?? '', 'harga': double.tryParse('${p['harga']}') ?? 0,
        'deskripsi': p['deskripsi'] ?? '', 'gambar_url': p['gambar_url'] ?? '',
        'kategori': p['kategori'] ?? '', 'stok': p['stok'] ?? 0, 'last_synced': now,
      });
    }
  }

  Future<List<Map<String, dynamic>>> getCachedProducts() async {
    final db = await database;
    return await db.query('local_products', orderBy: 'id ASC');
  }
}
