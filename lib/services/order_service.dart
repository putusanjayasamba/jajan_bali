import 'package:sqflite/sqflite.dart';

import '../models/order.dart';
import '../models/order_item.dart';
import '../models/production_row.dart';
import 'database_service.dart';

class OrderService {
  Future<Database> get _db => DatabaseService.instance.database;

  /// Total pcs yang sudah dipesan untuk satu tanggal ambil (semua produk).
  Future<int> usedQty(String pickupDateKey) async {
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(oi.qty), 0) AS used '
      'FROM order_items oi JOIN orders o ON o.id = oi.order_id '
      'WHERE o.pickup_date = ?',
      [pickupDateKey],
    );
    return (rows.first['used'] as num).toInt();
  }

  Future<int> insert(Order order) async {
    final db = await _db;
    return db.transaction((txn) async {
      final id = await txn.insert('orders', order.toMap()..remove('id'));
      for (final item in order.items) {
        await txn.insert('order_items', item.toMap(orderId: id)..remove('id'));
      }
      return id;
    });
  }

  /// Semua pesanan (atau satu tanggal ambil saja jika [pickupDate] diisi).
  Future<List<Order>> all({String? pickupDate}) async {
    final db = await _db;
    final rows = await db.query(
      'orders',
      where: pickupDate == null ? null : 'pickup_date = ?',
      whereArgs: pickupDate == null ? null : [pickupDate],
      orderBy: 'pickup_date ASC, id ASC',
    );
    final result = <Order>[];
    for (final row in rows) {
      final id = row['id'] as int;
      final itemRows = await db.query(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [id],
        orderBy: 'id ASC',
      );
      final paidRows = await db.rawQuery(
        'SELECT COALESCE(SUM(amount), 0) AS paid FROM payments WHERE order_id = ?',
        [id],
      );
      result.add(Order.fromMap(
        row,
        items: itemRows.map(OrderItem.fromMap).toList(),
        paidAmount: (paidRows.first['paid'] as num).toInt(),
      ));
    }
    return result;
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  /// Daftar produksi dapur: total pcs per produk untuk satu tanggal ambil.
  Future<List<ProductionRow>> productionRows(String pickupDateKey) async {
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT oi.product_name AS product_name, SUM(oi.qty) AS qty '
      'FROM order_items oi JOIN orders o ON o.id = oi.order_id '
      'WHERE o.pickup_date = ? '
      'GROUP BY oi.product_name ORDER BY oi.product_name COLLATE NOCASE ASC',
      [pickupDateKey],
    );
    return rows.map(ProductionRow.fromMap).toList();
  }
}
