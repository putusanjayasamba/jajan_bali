import 'package:flutter/foundation.dart';

import '../logic/payment_rules.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../services/payment_service.dart';

/// MODUL 3: pembayaran DP dan pelunasan.
class PaymentProvider extends ChangeNotifier {
  PaymentProvider({PaymentService? service})
      : _service = service ?? PaymentService();

  final PaymentService _service;

  Future<List<Payment>> history(int orderId) => _service.forOrder(orderId);

  /// Mencatat pembayaran berikutnya (DP dulu, lalu pelunasan).
  /// Mengembalikan pesan error, atau null jika berhasil.
  Future<String?> pay(Order order) async {
    final due = PaymentRules.nextDue(
      total: order.total,
      dp: order.dpAmount,
      paid: order.paidAmount,
    );
    if (due == null) return 'Pesanan ini sudah lunas.';
    try {
      await _service.insert(Payment(
        orderId: order.id!,
        type: due.type,
        amount: due.amount,
        paidAt: DateTime.now().toIso8601String(),
      ));
    } catch (e) {
      return 'Gagal mencatat pembayaran: $e';
    }
    notifyListeners();
    return null;
  }
}
