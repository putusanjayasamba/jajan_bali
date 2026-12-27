import 'package:sqflite/sqflite.dart';

import '../models/payment.dart';
import 'database_service.dart';

class PaymentService {
  Future<Database> get _db => DatabaseService.instance.database;

  Future<int> insert(Payment p) async {
    final db = await _db;
    return db.insert('payments', p.toMap()..remove('id'));
  }

  Future<List<Payment>> forOrder(int orderId) async {
    final db = await _db;
    final rows = await db.query(
      'payments',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'id ASC',
    );
    return rows.map(Payment.fromMap).toList();
  }
}
