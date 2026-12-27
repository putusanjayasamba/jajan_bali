import 'package:flutter_test/flutter_test.dart';
import 'package:jajan_bali_po/logic/capacity.dart';
import 'package:jajan_bali_po/logic/order_validator.dart';
import 'package:jajan_bali_po/logic/pricing.dart';
import 'package:jajan_bali_po/models/order_item.dart';

void main() {
  final now = DateTime(2026, 1, 9, 10, 0);
  final pickup = DateTime(2026, 1, 12);

  List<OrderItem> items(int qty) => [
        Pricing.itemFor(
          productId: 1, productName: 'Klepon', unitPrice: 3500, qty: qty),
      ];

  group('Kapasitas produksi 200 pcs per tanggal', () {
    test('Contoh uji: sisa 20 pcs, pesan 30 pcs -> ditolak', () {
      final result = OrderValidator.validate(
        items: items(30),
        pickupDate: pickup,
        now: now,
        usedQty: 180,
      );
      expect(result.ok, isFalse);
      expect(result.message, contains('sisa 20 pcs'));
    });

    test('Pesan pas sebesar sisa kapasitas -> diterima', () {
      final result = OrderValidator.validate(
        items: items(20),
        pickupDate: pickup,
        now: now,
        usedQty: 180,
      );
      expect(result.ok, isTrue);
    });

    test('Lebih 1 pcs dari sisa -> ditolak', () {
      expect(Capacity.canAccept(180, 21), isFalse);
      expect(Capacity.canAccept(180, 20), isTrue);
    });

    test('Kapasitas dihitung gabungan semua produk dalam satu pesanan', () {
      final mixed = [
        Pricing.itemFor(productId: 1, productName: 'A', unitPrice: 3500, qty: 100),
        Pricing.itemFor(productId: 2, productName: 'B', unitPrice: 4000, qty: 101),
      ];
      final result = OrderValidator.validate(
        items: mixed,
        pickupDate: pickup,
        now: now,
        usedQty: 0,
      );
      expect(result.ok, isFalse);
    });

    test('Sisa kapasitas tidak pernah negatif', () {
      expect(Capacity.remaining(0), 200);
      expect(Capacity.remaining(180), 20);
      expect(Capacity.remaining(250), 0);
    });

    test('Pesanan kosong ditolak', () {
      final result = OrderValidator.validate(
        items: const [],
        pickupDate: pickup,
        now: now,
        usedQty: 0,
      );
      expect(result.ok, isFalse);
    });
  });
}
