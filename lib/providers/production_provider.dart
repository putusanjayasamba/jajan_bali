import 'package:flutter/foundation.dart';

import '../logic/capacity.dart';
import '../logic/date_utils.dart';
import '../models/order.dart';
import '../models/production_row.dart';
import '../services/order_service.dart';
import 'load_status.dart';

/// MODUL 2: kapasitas produksi harian dan daftar produksi per tanggal.
class ProductionProvider extends ChangeNotifier {
  ProductionProvider({OrderService? service})
      : _service = service ?? OrderService();

  final OrderService _service;

  DateTime selectedDate = _tomorrow();
  int used = 0;
  List<ProductionRow> rows = const [];
  List<Order> orders = const [];
  LoadStatus status = LoadStatus.loading;
  String? error;

  static DateTime _tomorrow() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day + 1);
  }

  int get remaining => Capacity.remaining(used);

  Future<void> setDate(DateTime date) {
    selectedDate = dateOnly(date);
    return load();
  }

  Future<void> load() async {
    status = LoadStatus.loading;
    notifyListeners();
    try {
      final key = dateKey(selectedDate);
      used = await _service.usedQty(key);
      rows = await _service.productionRows(key);
      orders = await _service.all(pickupDate: key);
      status = LoadStatus.ready;
      error = null;
    } catch (e) {
      status = LoadStatus.error;
      error = 'Gagal memuat data produksi: $e';
    }
    notifyListeners();
  }
}
