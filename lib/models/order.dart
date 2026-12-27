import '../logic/payment_rules.dart';
import 'order_item.dart';

class Order {
  const Order({
    this.id,
    required this.customerName,
    required this.phone,
    required this.pickupDate,
    required this.createdAt,
    required this.total,
    required this.dpAmount,
    this.items = const [],
    this.paidAmount = 0,
  });

  final int? id;
  final String customerName;
  final String phone;

  /// Tanggal ambil, format yyyy-MM-dd.
  final String pickupDate;
  final String createdAt;
  final int total;
  final int dpAmount;

  /// Tidak disimpan di tabel orders (ada di tabel order_items).
  final List<OrderItem> items;

  /// Jumlah pembayaran yang sudah masuk (dihitung dari tabel payments).
  final int paidAmount;

  int get totalQty => items.fold<int>(0, (s, i) => s + i.qty);
  int get remaining => PaymentRules.remaining(total, paidAmount);
  PaymentStatus get status =>
      PaymentRules.status(total: total, dp: dpAmount, paid: paidAmount);

  Map<String, Object?> toMap() => {
        'id': id,
        'customer_name': customerName,
        'phone': phone,
        'pickup_date': pickupDate,
        'created_at': createdAt,
        'total': total,
        'dp_amount': dpAmount,
      };

  factory Order.fromMap(
    Map<String, Object?> m, {
    List<OrderItem> items = const [],
    int paidAmount = 0,
  }) {
    return Order(
      id: m['id'] as int?,
      customerName: m['customer_name'] as String,
      phone: m['phone'] as String,
      pickupDate: m['pickup_date'] as String,
      createdAt: m['created_at'] as String,
      total: m['total'] as int,
      dpAmount: m['dp_amount'] as int,
      items: items,
      paidAmount: paidAmount,
    );
  }
}
