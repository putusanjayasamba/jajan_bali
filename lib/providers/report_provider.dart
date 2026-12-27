import 'package:flutter/foundation.dart';

import '../logic/date_utils.dart';
import '../logic/report.dart';
import '../services/order_service.dart';
import 'load_status.dart';

/// MODUL 3: laporan penjualan berdasarkan rentang tanggal ambil.
class ReportProvider extends ChangeNotifier {
  ReportProvider({OrderService? service})
      : _service = service ?? OrderService();

  final OrderService _service;

  DateTime from = _monthStart();
  DateTime to = _monthEnd();
  SalesReport report = const SalesReport.empty();
  LoadStatus status = LoadStatus.loading;
  String? error;

  static DateTime _monthStart() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, 1);
  }

  static DateTime _monthEnd() {
    final n = DateTime.now();
    return DateTime(n.year, n.month + 1, 0);
  }

  Future<void> setRange(DateTime newFrom, DateTime newTo) {
    from = dateOnly(newFrom);
    to = dateOnly(newTo);
    return load();
  }

  Future<void> load() async {
    status = LoadStatus.loading;
    notifyListeners();
    try {
      final orders = await _service.all();
      report = SalesReport.build(
        orders,
        fromKey: dateKey(from),
        toKey: dateKey(to),
      );
      status = LoadStatus.ready;
      error = null;
    } catch (e) {
      status = LoadStatus.error;
      error = 'Gagal memuat laporan: $e';
    }
    notifyListeners();
  }
}
