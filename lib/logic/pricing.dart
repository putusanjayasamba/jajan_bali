import '../models/order_item.dart';
import 'rules.dart';

/// Perhitungan harga, diskon, dan DP. Semua dalam rupiah (int).
class Pricing {
  Pricing._();

  /// Diskon untuk satu produk: berlaku jika qty >= batas minimum.
  /// Pembulatan setengah ke atas ke rupiah terdekat.
  static int discountFor(int unitPrice, int qty) {
    if (qty < Rules.discountMinQty) return 0;
    final gross = unitPrice * qty;
    return (gross * Rules.discountPercent + 50) ~/ 100;
  }

  /// Total satu baris produk setelah diskon.
  static int lineTotal(int unitPrice, int qty) {
    return unitPrice * qty - discountFor(unitPrice, qty);
  }

  static OrderItem itemFor({
    required int productId,
    required String productName,
    required int unitPrice,
    required int qty,
  }) {
    return OrderItem(
      productId: productId,
      productName: productName,
      unitPrice: unitPrice,
      qty: qty,
      lineTotal: lineTotal(unitPrice, qty),
    );
  }

  static int orderTotal(Iterable<OrderItem> items) {
    return items.fold<int>(0, (sum, i) => sum + i.lineTotal);
  }

  /// DP = 50% dari total, dibulatkan ke atas ke kelipatan Rp1.000.
  /// Tidak pernah melebihi total.
  static int dpFor(int total) {
    if (total <= 0) return 0;
    const unit = 100 * Rules.dpRounding;
    final dp = ((total * Rules.dpPercent + unit - 1) ~/ unit) * Rules.dpRounding;
    return dp > total ? total : dp;
  }
}
