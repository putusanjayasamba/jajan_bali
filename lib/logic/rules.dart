/// Semua angka aturan bisnis ada di SATU tempat ini.
///
/// Kalau dosen meminta mengubah aturan (kapasitas, jam tutup, diskon, DP),
/// cukup ubah konstanta di sini lalu jalankan ulang `flutter test`.
class Rules {
  Rules._();

  /// Kapasitas produksi per tanggal ambil, untuk semua produk (pcs).
  static const int dailyCapacity = 200;

  /// Pesanan ditutup H-1 pukul 15.00.
  static const int cutoffDaysBefore = 1;
  static const int cutoffHour = 15;

  /// Pesan >= 50 pcs untuk satu produk: diskon 10% untuk produk itu.
  static const int discountMinQty = 50;
  static const int discountPercent = 10;

  /// DP 50% dari total, dibulatkan ke atas ke kelipatan Rp1.000.
  static const int dpPercent = 50;
  static const int dpRounding = 1000;
}
