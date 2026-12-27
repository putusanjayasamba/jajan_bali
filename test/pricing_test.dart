import 'package:flutter_test/flutter_test.dart';
import 'package:jajan_bali_po/logic/pricing.dart';

void main() {
  group('Harga, diskon, dan DP', () {
    test('Contoh uji: 30 pcs Rp3.500 -> total Rp105.000, DP Rp53.000', () {
      final total = Pricing.lineTotal(3500, 30);
      expect(total, 105000);
      expect(Pricing.dpFor(total), 53000);
    });

    test('Contoh uji: 60 pcs Rp3.500 -> total Rp189.000, DP Rp95.000', () {
      final total = Pricing.lineTotal(3500, 60);
      expect(total, 189000);
      expect(Pricing.dpFor(total), 95000);
    });

    test('49 pcs belum dapat diskon', () {
      expect(Pricing.discountFor(3500, 49), 0);
      expect(Pricing.lineTotal(3500, 49), 171500);
    });

    test('Tepat 50 pcs sudah dapat diskon 10%', () {
      expect(Pricing.discountFor(3500, 50), 17500);
      expect(Pricing.lineTotal(3500, 50), 157500);
    });

    test('Diskon hanya untuk produk yang jumlahnya >= 50', () {
      final a = Pricing.itemFor(
        productId: 1, productName: 'Klepon', unitPrice: 3500, qty: 60);
      final b = Pricing.itemFor(
        productId: 2, productName: 'Laklak', unitPrice: 4000, qty: 10);
      expect(a.lineTotal, 189000);
      expect(b.lineTotal, 40000);
      expect(Pricing.orderTotal([a, b]), 229000);
    });

    test('DP yang sudah kelipatan Rp1.000 tidak dibulatkan lagi', () {
      expect(Pricing.dpFor(100000), 50000);
    });

    test('DP dibulatkan ke atas ke kelipatan Rp1.000', () {
      expect(Pricing.dpFor(105000), 53000); // 52.500 -> 53.000
      expect(Pricing.dpFor(100001), 51000); // 50.000,5 -> 51.000
    });

    test('DP tidak pernah melebihi total', () {
      expect(Pricing.dpFor(100), 100);
      expect(Pricing.dpFor(0), 0);
    });
  });
}
