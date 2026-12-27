import 'rules.dart';

/// Kapasitas produksi harian (semua produk digabung).
class Capacity {
  Capacity._();

  /// Sisa kapasitas pada satu tanggal ambil (tidak pernah negatif).
  static int remaining(int used) {
    final r = Rules.dailyCapacity - used;
    return r < 0 ? 0 : r;
  }

  /// Pesanan diterima hanya jika seluruhnya muat di sisa kapasitas.
  static bool canAccept(int used, int requested) {
    return used + requested <= Rules.dailyCapacity;
  }
}
