import 'package:flutter/foundation.dart';

/// Mode pengguna aplikasi (tanpa login): pelanggan atau pemilik UMKM.
enum AppMode { pelanggan, pemilik }

extension AppModeLabel on AppMode {
  String get label => this == AppMode.pelanggan ? 'Pelanggan' : 'Pemilik';

  String get description => this == AppMode.pelanggan
      ? 'Lihat katalog & buat pesanan'
      : 'Kelola produk, dapur & laporan';
}

/// Menyimpan mode aktif agar seluruh layar mengikuti peran yang dipilih.
class ModeProvider extends ChangeNotifier {
  AppMode _mode = AppMode.pemilik;

  AppMode get mode => _mode;
  bool get isPelanggan => _mode == AppMode.pelanggan;
  bool get isPemilik => _mode == AppMode.pemilik;

  void setMode(AppMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    notifyListeners();
  }
}
