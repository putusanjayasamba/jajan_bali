import 'package:flutter_test/flutter_test.dart';
import 'package:jajan_bali_po/logic/payment_rules.dart';
import 'package:jajan_bali_po/logic/pricing.dart';
import 'package:jajan_bali_po/logic/report.dart';
import 'package:jajan_bali_po/models/order.dart';

Order makeOrder({
  required String date,
  required int qty,
  required int unitPrice,
  int paid = 0,
  String product = 'Klepon',
}) {
  final item = Pricing.itemFor(
    productId: 1,
    productName: product,
    unitPrice: unitPrice,
    qty: qty,
  );
  final total = Pricing.orderTotal([item]);
  return Order(
    id: 1,
    customerName: 'Ayu',
    phone: '081234567890',
    pickupDate: date,
    createdAt: '2026-01-01T10:00:00',
    total: total,
    dpAmount: Pricing.dpFor(total),
    items: [item],
    paidAmount: paid,
  );
}

void main() {
  group('Pembayaran DP dan pelunasan', () {
    test('Status berubah: menunggu DP -> DP dibayar -> lunas', () {
      expect(PaymentRules.status(total: 105000, dp: 53000, paid: 0),
          PaymentStatus.menungguDp);
      expect(PaymentRules.status(total: 105000, dp: 53000, paid: 53000),
          PaymentStatus.dpDibayar);
      expect(PaymentRules.status(total: 105000, dp: 53000, paid: 105000),
          PaymentStatus.lunas);
    });

    test('Pembayaran berikutnya: DP dulu, lalu pelunasan Rp52.000', () {
      final first = PaymentRules.nextDue(total: 105000, dp: 53000, paid: 0)!;
      expect(first.type, PaymentType.dp);
      expect(first.amount, 53000);

      final second = PaymentRules.nextDue(total: 105000, dp: 53000, paid: 53000)!;
      expect(second.type, PaymentType.pelunasan);
      expect(second.amount, 52000);

      expect(PaymentRules.nextDue(total: 105000, dp: 53000, paid: 105000), isNull);
    });

    test('Sisa tagihan tidak pernah negatif', () {
      expect(PaymentRules.remaining(105000, 53000), 52000);
      expect(PaymentRules.remaining(105000, 200000), 0);
    });
  });

  group('Laporan penjualan', () {
    final orders = [
      makeOrder(date: '2026-01-10', qty: 30, unitPrice: 3500, paid: 53000),
      makeOrder(date: '2026-01-11', qty: 60, unitPrice: 3500, paid: 189000),
      makeOrder(date: '2026-02-01', qty: 10, unitPrice: 4000, product: 'Laklak'),
    ];

    test('Total penjualan, diterima, dan belum dibayar', () {
      final r = SalesReport.build(orders,
          fromKey: '2026-01-01', toKey: '2026-01-31');
      expect(r.orderCount, 2);
      expect(r.totalSales, 105000 + 189000);
      expect(r.totalPaid, 53000 + 189000);
      expect(r.outstanding, 52000);
    });

    test('Rentang tanggal memfilter berdasarkan tanggal ambil', () {
      final r = SalesReport.build(orders,
          fromKey: '2026-02-01', toKey: '2026-02-28');
      expect(r.orderCount, 1);
      expect(r.perProduct.single.name, 'Laklak');
      expect(r.perProduct.single.revenue, 40000);
    });

    test('Rekap per produk menjumlahkan pcs dan pendapatan', () {
      final r = SalesReport.build(orders);
      final klepon = r.perProduct.firstWhere((p) => p.name == 'Klepon');
      expect(klepon.qty, 90);
      expect(klepon.revenue, 294000);
    });
  });
}
