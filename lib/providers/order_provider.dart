import 'package:flutter/foundation.dart';

import '../logic/date_utils.dart';
import '../logic/order_validator.dart';
import '../logic/pricing.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../services/order_service.dart';
import 'load_status.dart';

/// MODUL 1: pemesanan oleh pelanggan (juga dipakai Modul 3 untuk daftar pesanan).
class OrderProvider extends ChangeNotifier {
  OrderProvider({OrderService? service}) : _service = service ?? OrderService();

  final OrderService _service;

  List<Order> orders = const [];
  LoadStatus status = LoadStatus.loading;
  String? error;

  Future<void> load() async {
    status = LoadStatus.loading;
    notifyListeners();
    try {
      orders = await _service.all();
      status = LoadStatus.ready;
      error = null;
    } catch (e) {
      status = LoadStatus.error;
      error = 'Gagal memuat pesanan: $e';
    }
    notifyListeners();
  }

  /// Pcs yang sudah terpesan pada [pickupDate] (untuk menampilkan sisa kapasitas).
  Future<int> usedQty(DateTime pickupDate) {
    return _service.usedQty(dateKey(pickupDate));
  }

  /// Mengembalikan pesan penolakan/error, atau null jika pesanan diterima.
  Future<String?> placeOrder({
    required String customerName,
    required String phone,
    required DateTime pickupDate,
    required List<OrderItem> items,
    DateTime? now,
  }) async {
    final current = now ?? DateTime.now();
    try {
      final used = await _service.usedQty(dateKey(pickupDate));
      final result = OrderValidator.validate(
        items: items,
        pickupDate: pickupDate,
        now: current,
        usedQty: used,
      );
      if (!result.ok) return result.message;

      final total = Pricing.orderTotal(items);
      await _service.insert(Order(
        customerName: customerName.trim(),
        phone: phone.trim(),
        pickupDate: dateKey(pickupDate),
        createdAt: current.toIso8601String(),
        total: total,
        dpAmount: Pricing.dpFor(total),
        items: items,
      ));
    } catch (e) {
      return 'Gagal menyimpan pesanan: $e';
    }
    await load();
    return null;
  }

  Future<String?> remove(int id) async {
    try {
      await _service.delete(id);
    } catch (e) {
      return 'Gagal menghapus pesanan: $e';
    }
    await load();
    return null;
  }
}
