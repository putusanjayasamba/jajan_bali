import 'package:flutter_test/flutter_test.dart';
import 'package:jajan_bali_po/logic/cutoff.dart';
import 'package:jajan_bali_po/logic/order_validator.dart';
import 'package:jajan_bali_po/logic/pricing.dart';

void main() {
  final pickup = DateTime(2026, 1, 10);

  group('Batas pemesanan H-1 pukul 15.00', () {
    test('Batas waktu = H-1 pukul 15.00', () {
      expect(OrderCutoff.deadlineFor(pickup), DateTime(2026, 1, 9, 15, 0));
    });

    test('14.59 di H-1 masih dibuka', () {
      expect(OrderCutoff.isOpen(pickup, DateTime(2026, 1, 9, 14, 59)), isTrue);
    });

    test('Tepat 15.00 di H-1 sudah ditutup', () {
      expect(OrderCutoff.isOpen(pickup, DateTime(2026, 1, 9, 15, 0)), isFalse);
    });

    test('Setelah 15.00 di H-1 ditutup', () {
      expect(OrderCutoff.isOpen(pickup, DateTime(2026, 1, 9, 15, 1)), isFalse);
    });

    test('Pemesanan di hari-H ditutup', () {
      expect(OrderCutoff.isOpen(pickup, DateTime(2026, 1, 10, 8, 0)), isFalse);
    });

    test('Batas waktu melewati pergantian bulan (1 Maret -> 28 Februari)', () {
      expect(
        OrderCutoff.deadlineFor(DateTime(2026, 3, 1)),
        DateTime(2026, 2, 28, 15, 0),
      );
    });

    test('Tanggal ambil paling awal: sebelum 15.00 besok, sesudahnya lusa', () {
      expect(
        OrderCutoff.earliestOpenDate(DateTime(2026, 1, 9, 14, 59)),
        DateTime(2026, 1, 10),
      );
      expect(
        OrderCutoff.earliestOpenDate(DateTime(2026, 1, 9, 15, 0)),
        DateTime(2026, 1, 11),
      );
    });

    test('Validator menolak pesanan setelah batas waktu', () {
      final result = OrderValidator.validate(
        items: [
          Pricing.itemFor(
            productId: 1, productName: 'Klepon', unitPrice: 3500, qty: 10),
        ],
        pickupDate: pickup,
        now: DateTime(2026, 1, 9, 15, 0),
        usedQty: 0,
      );
      expect(result.ok, isFalse);
      expect(result.message, contains('ditutup'));
    });
  });
}
