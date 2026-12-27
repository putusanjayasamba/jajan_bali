import '../models/order_item.dart';
import 'capacity.dart';
import 'cutoff.dart';
import 'rules.dart';

class ValidationResult {
  const ValidationResult.ok()
      : ok = true,
        message = null;
  const ValidationResult.rejected(String this.message) : ok = false;

  final bool ok;
  final String? message;
}

/// Aturan penerimaan pesanan: jumlah valid, belum lewat batas waktu, muat kapasitas.
class OrderValidator {
  OrderValidator._();

  static ValidationResult validate({
    required List<OrderItem> items,
    required DateTime pickupDate,
    required DateTime now,
    required int usedQty,
  }) {
    if (items.isEmpty) {
      return const ValidationResult.rejected('Pilih minimal satu produk.');
    }
    if (items.any((i) => i.qty <= 0)) {
      return const ValidationResult.rejected('Jumlah harus lebih dari 0.');
    }
    if (!OrderCutoff.isOpen(pickupDate, now)) {
      return const ValidationResult.rejected(
        'Pemesanan untuk tanggal ini sudah ditutup '
        '(batas H-${Rules.cutoffDaysBefore} pukul ${Rules.cutoffHour}.00).',
      );
    }
    final requested = items.fold<int>(0, (s, i) => s + i.qty);
    if (!Capacity.canAccept(usedQty, requested)) {
      return ValidationResult.rejected(
        'Kapasitas tidak cukup: sisa ${Capacity.remaining(usedQty)} pcs, '
        'pesanan $requested pcs.',
      );
    }
    return const ValidationResult.ok();
  }
}
