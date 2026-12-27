import 'date_utils.dart';
import 'rules.dart';

/// Batas waktu pemesanan: ditutup H-1 pukul 15.00 dari tanggal ambil.
class OrderCutoff {
  OrderCutoff._();

  /// Waktu penutupan pesanan untuk [pickupDate].
  static DateTime deadlineFor(DateTime pickupDate) {
    return DateTime(
      pickupDate.year,
      pickupDate.month,
      pickupDate.day - Rules.cutoffDaysBefore,
      Rules.cutoffHour,
    );
  }

  /// Pesanan masih dibuka selama [now] SEBELUM batas (tepat pukul 15.00 sudah tutup).
  static bool isOpen(DateTime pickupDate, DateTime now) {
    return now.isBefore(deadlineFor(pickupDate));
  }

  /// Tanggal ambil paling awal yang masih bisa dipesan.
  static DateTime earliestOpenDate(DateTime now) {
    var d = dateOnly(now);
    while (!isOpen(d, now)) {
      d = DateTime(d.year, d.month, d.day + 1);
    }
    return d;
  }
}
