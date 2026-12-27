import '../models/order.dart';

class ProductSales {
  const ProductSales({
    required this.name,
    required this.qty,
    required this.revenue,
  });
  final String name;
  final int qty;
  final int revenue;
}

/// Laporan penjualan berdasarkan tanggal ambil. Logika murni (tanpa database).
class SalesReport {
  const SalesReport({
    required this.orderCount,
    required this.totalSales,
    required this.totalPaid,
    required this.perProduct,
  });

  const SalesReport.empty()
      : orderCount = 0,
        totalSales = 0,
        totalPaid = 0,
        perProduct = const [];

  final int orderCount;
  final int totalSales;
  final int totalPaid;
  final List<ProductSales> perProduct;

  /// Penjualan yang belum dibayar pelanggan.
  int get outstanding => totalSales - totalPaid;

  /// [fromKey] dan [toKey] berformat yyyy-MM-dd (inklusif).
  static SalesReport build(
    List<Order> orders, {
    String? fromKey,
    String? toKey,
  }) {
    var count = 0;
    var sales = 0;
    var paid = 0;
    final qty = <String, int>{};
    final revenue = <String, int>{};

    for (final o in orders) {
      if (fromKey != null && o.pickupDate.compareTo(fromKey) < 0) continue;
      if (toKey != null && o.pickupDate.compareTo(toKey) > 0) continue;
      count++;
      sales += o.total;
      paid += o.paidAmount;
      for (final i in o.items) {
        qty[i.productName] = (qty[i.productName] ?? 0) + i.qty;
        revenue[i.productName] = (revenue[i.productName] ?? 0) + i.lineTotal;
      }
    }

    final list = [
      for (final e in qty.entries)
        ProductSales(name: e.key, qty: e.value, revenue: revenue[e.key] ?? 0),
    ]..sort((a, b) => b.revenue.compareTo(a.revenue));

    return SalesReport(
      orderCount: count,
      totalSales: sales,
      totalPaid: paid,
      perProduct: list,
    );
  }
}
