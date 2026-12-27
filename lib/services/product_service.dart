import 'package:sqflite/sqflite.dart';

import '../models/product.dart';
import 'database_service.dart';

class ProductService {
  Future<Database> get _db => DatabaseService.instance.database;

  Future<List<Product>> all() async {
    final db = await _db;
    final rows = await db.query('products', orderBy: 'name COLLATE NOCASE ASC');
    return rows.map(Product.fromMap).toList();
  }

  Future<int> insert(Product p) async {
    final db = await _db;
    return db.insert('products', p.toMap()..remove('id'));
  }

  Future<int> update(Product p) async {
    final db = await _db;
    return db.update('products', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
